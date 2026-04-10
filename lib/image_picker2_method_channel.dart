import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'image_picker2_platform_interface.dart';

/// An implementation of [ImagePicker2Platform] that uses method channels.
class MethodChannelImagePicker2 extends ImagePicker2Platform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('image_picker2');

  @override
  Future<String?> getPlatformVersion() async {
    final version = await methodChannel.invokeMethod<String>('getPlatformVersion');
    return version;
  }
}
