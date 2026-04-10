package com.antigravity.image_picker2

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.net.Uri
import android.os.Build
import android.provider.MediaStore
import android.util.Log
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result
import io.flutter.plugin.common.PluginRegistry
import java.io.File
import java.io.FileOutputStream
import java.io.InputStream
import java.util.UUID

class ImagePicker2Plugin : FlutterPlugin, MethodCallHandler, ActivityAware, PluginRegistry.ActivityResultListener {
    private lateinit var channel: MethodChannel
    private var activity: Activity? = null
    private var pendingResult: Result? = null
    private val PICK_MEDIA_REQUEST_CODE = 2304
    
    private var maxWidth: Int? = null
    private var quality: Int? = null
    private var pickerType: String? = "image"
    private var userLimit: Int = 1

    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(flutterPluginBinding.binaryMessenger, "image_picker2")
        channel.setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        if (call.method == "pickMedia") {
            val currentActivity = activity
            if (currentActivity == null) {
                result.error("NO_ACTIVITY", "Activity is null", null)
                return
            }
            
            pendingResult = result
            userLimit = call.argument<Int>("limit") ?: 1
            maxWidth = call.argument<Int>("maxWidth")
            quality = call.argument<Int>("quality")
            pickerType = call.argument<String>("type") ?: "image"
            
            val mimeType = when (pickerType) {
                "video" -> "video/*"
                "any" -> "*/*"
                else -> "image/*"
            }
            
            val intent = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU || isPhotoPickerAvailable(currentActivity)) {
                Intent("android.provider.action.PICK_IMAGES").apply {
                    type = mimeType
                    if (userLimit > 1) {
                        putExtra("android.provider.extra.PICK_IMAGES_MAX", userLimit)
                    }
                }
            } else {
                Intent(Intent.ACTION_GET_CONTENT).apply {
                    type = mimeType
                    addCategory(Intent.CATEGORY_OPENABLE)
                    putExtra(Intent.EXTRA_ALLOW_MULTIPLE, userLimit > 1)
                }
            }

            try {
                currentActivity.startActivityForResult(Intent.createChooser(intent, "Select Media"), PICK_MEDIA_REQUEST_CODE)
            } catch (e: Exception) {
                Log.e("ImagePicker2", "Failed to launch gallery: ${e.message}")
                result.error("LAUNCH_FAILED", "Could not open gallery", e.message)
                pendingResult = null
            }
        } else if (call.method == "getPlatformVersion") {
            result.success("Android ${Build.VERSION.RELEASE}")
        } else {
            result.notImplemented()
        }
    }

    private fun isPhotoPickerAvailable(context: Context): Boolean {
        val intent = Intent("android.provider.action.PICK_IMAGES")
        return intent.resolveActivity(context.packageManager) != null
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode == PICK_MEDIA_REQUEST_CODE) {
            if (resultCode == Activity.RESULT_OK && data != null) {
                val uris = mutableListOf<Uri>()
                val clipData = data.clipData
                if (clipData != null) {
                    val count = if (clipData.itemCount < userLimit) clipData.itemCount else userLimit
                    for (i in 0 until count) {
                        uris.add(clipData.getItemAt(i).uri)
                    }
                } else {
                    data.data?.let { uris.add(it) }
                }
                processMedia(uris)
            } else if (resultCode == Activity.RESULT_CANCELED) {
                pendingResult?.success(null)
            } else {
                pendingResult?.error("PICK_FAILED", "Operation failed", null)
            }
            pendingResult = null
            return true
        }
        return false
    }

    private fun processMedia(uris: List<Uri>) {
        val resultPaths = mutableListOf<String>()
        val context = activity?.applicationContext ?: return

        for (uri in uris) {
            try {
                val mimeType = context.contentResolver.getType(uri) ?: ""
                val path = if (mimeType.startsWith("video/")) {
                    copyToTempFile(context, uri)
                } else {
                    processAndSaveImage(context, uri)
                }
                if (path != null) resultPaths.add(path)
            } catch (e: Exception) {
                Log.e("ImagePicker2", "Error processing media: ${e.message}")
            }
        }
        pendingResult?.success(resultPaths)
    }

    private fun copyToTempFile(context: Context, uri: Uri): String? {
        val extension = context.contentResolver.getType(uri)?.split("/")?.last() ?: "mp4"
        val tempFile = File(context.cacheDir, "picked_${UUID.randomUUID()}.$extension")
        val inputStream: InputStream = context.contentResolver.openInputStream(uri) ?: return null
        val outputStream = FileOutputStream(tempFile)
        inputStream.copyTo(outputStream)
        inputStream.close()
        outputStream.close()
        return tempFile.absolutePath
    }

    private fun processAndSaveImage(context: Context, uri: Uri): String? {
        val tempFile = File(context.cacheDir, "picked_${UUID.randomUUID()}.jpg")
        
        val options = BitmapFactory.Options()
        options.inJustDecodeBounds = true
        BitmapFactory.decodeStream(context.contentResolver.openInputStream(uri), null, options)
        
        var sampleSize = 1
        maxWidth?.let { maxW ->
            if (options.outWidth > maxW) {
                sampleSize = options.outWidth / maxW
            }
        }
        
        options.inJustDecodeBounds = false
        options.inSampleSize = sampleSize
        
        val bitmap: Bitmap? = BitmapFactory.decodeStream(context.contentResolver.openInputStream(uri), null, options)
        if (bitmap == null) return null
        
        // Smart-cast fix: create a non-null reference
        val safeBitmap: Bitmap = bitmap
        var processedBitmap: Bitmap = safeBitmap

        maxWidth?.let { maxW ->
            if (safeBitmap.width > maxW) {
                val aspectRatio = safeBitmap.height.toDouble() / safeBitmap.width.toDouble()
                val targetHeight = (maxW * aspectRatio).toInt()
                processedBitmap = Bitmap.createScaledBitmap(safeBitmap, maxW, targetHeight, true)
            }
        }

        val outputStream = FileOutputStream(tempFile)
        processedBitmap.compress(Bitmap.CompressFormat.JPEG, quality ?: 100, outputStream)
        outputStream.flush()
        outputStream.close()
        
        return tempFile.absolutePath
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity
        binding.addActivityResultListener(this)
    }

    override fun onDetachedFromActivityForConfigChanges() {
        activity = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activity = null
        activity = binding.activity
        binding.addActivityResultListener(this)
    }

    override fun onDetachedFromActivity() {
        activity = null
    }
}
