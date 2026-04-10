import Flutter
import UIKit
import PhotosUI

public class ImagePicker2Plugin: NSObject, FlutterPlugin, PHPickerViewControllerDelegate {
    private var result: FlutterResult?
    private var maxWidth: Int?
    private var quality: Int?

    public static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(name: "image_picker2", binaryMessenger: registrar.messenger())
        let instance = ImagePicker2Plugin()
        registrar.addMethodCallDelegate(instance, channel: channel)
    }

    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        if call.method == "pickMedia" {
            self.result = result
            let args = call.arguments as? [String: Any]
            let limit = args?["limit"] as? Int ?? 1
            let typeString = args?["type"] as? String ?? "image"
            
            self.maxWidth = args?["maxWidth"] as? Int
            self.quality = args?["quality"] as? Int
            
            if #available(iOS 14, *) {
                var config = PHPickerConfiguration()
                config.selectionLimit = limit
                
                switch typeString {
                case "video":
                    config.filter = .videos
                case "any":
                    config.filter = nil // Any media
                default:
                    config.filter = .images
                }
                
                let picker = PHPickerViewController(configuration: config)
                picker.delegate = self
                
                if let rootViewController = UIApplication.shared.windows.first?.rootViewController {
                    rootViewController.present(picker, animated: true)
                } else {
                    result(FlutterError(code: "NO_VIEW_CONTROLLER", message: "Failed to find root view controller", details: nil))
                }
            } else {
                result(FlutterError(code: "UNSUPPORTED", message: "PHPicker requires iOS 14+", details: nil))
            }
        } else if call.method == "getPlatformVersion" {
            result("iOS " + UIDevice.current.systemVersion)
        } else {
            result(FlutterMethodNotImplemented)
        }
    }

    @available(iOS 14, *)
    public func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        picker.dismiss(animated: true)
        
        if results.isEmpty {
            self.result?(nil)
            self.result = nil
            return
        }
        
        var mediaPaths: [String] = []
        let group = DispatchGroup()
        
        for result in results {
            group.enter()
            let provider = result.itemProvider
            
            if provider.canLoadObject(ofClass: UIImage.self) {
                // Handle image
                provider.loadObject(ofClass: UIImage.self) { [weak self] (image, error) in
                    guard let self = self, let image = image as? UIImage else {
                        group.leave()
                        return
                    }
                    
                    var processedImage = image
                    if let maxW = self.maxWidth, image.size.width > CGFloat(maxW) {
                        let aspectRatio = image.size.height / image.size.width
                        let newSize = CGSize(width: CGFloat(maxW), height: CGFloat(maxW) * aspectRatio)
                        UIGraphicsBeginImageContextWithOptions(newSize, false, 1.0)
                        image.draw(in: CGRect(origin: .zero, size: newSize))
                        if let resized = UIGraphicsGetImageFromCurrentImageContext() {
                            processedImage = resized
                        }
                        UIGraphicsEndImageContext()
                    }
                    
                    let q = CGFloat(self.quality ?? 100) / 100.0
                    if let data = processedImage.jpegData(compressionQuality: q) {
                        let tempURL = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent(UUID().uuidString + ".jpg")
                        try? data.write(to: tempURL)
                        mediaPaths.append(tempURL.path)
                    }
                    group.leave()
                }
            } else {
                // Attempt to load as a general file (like video)
                provider.loadFileRepresentation(forTypeIdentifier: UTType.movie.identifier) { url, error in
                    if let url = url {
                        let tempDir = NSTemporaryDirectory()
                        let tempURL = URL(fileURLWithPath: tempDir).appendingPathComponent(UUID().uuidString + "." + url.pathExtension)
                        try? FileManager.default.copyItem(at: url, to: tempURL)
                        mediaPaths.append(tempURL.path)
                    }
                    group.leave()
                }
            }
        }
        
        group.notify(queue: .main) {
            self.result?(mediaPaths)
            self.result = nil
        }
    }
}
