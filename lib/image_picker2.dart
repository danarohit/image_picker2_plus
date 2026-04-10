import 'package:flutter/services.dart';

enum PickerMediaType { image, video, any }

class ImagePicker2 {
  static const MethodChannel _channel = MethodChannel('image_picker2');

  /// Pick multiple images/videos with a specific limit, quality and max width
  static Future<List<String>?> pickMedia({
    required int limit,
    PickerMediaType type = PickerMediaType.image,
    int? maxWidth,
    int? quality,
  }) async {
    try {
      final List<dynamic>? result = await _channel.invokeMethod('pickMedia', {
        'limit': limit,
        'type': type.name,
        'maxWidth': maxWidth,
        'quality': quality,
      });
      return result?.cast<String>();
    } on PlatformException catch (e) {
      print("Failed to pick media: ${e.message}");
      return null;
    }
  }

  // Backwards compatibility for pickImages
  static Future<List<String>?> pickImages({
    required int limit,
    int? maxWidth,
    int? quality,
  }) {
    return pickMedia(
      limit: limit,
      type: PickerMediaType.image,
      maxWidth: maxWidth,
      quality: quality,
    );
  }
}
