import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'image_picker2.dart';
import 'image_picker2_platform_interface.dart';

/// An implementation of [ImagePicker2Platform] that uses method channels.
class MethodChannelImagePicker2 extends ImagePicker2Platform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('image_picker2');

  @override
  Future<List<String>?> pickMedia({
    required int limit,
    PickerMediaType type = PickerMediaType.image,
    int? maxWidth,
    int? quality,
  }) async {
    final List<dynamic>? result = await methodChannel.invokeMethod(
      'pickMedia',
      <String, dynamic>{
        'limit': limit,
        'type': type.name,
        'maxWidth': maxWidth,
        'quality': quality,
      },
    );
    return result?.cast<String>();
  }
}
