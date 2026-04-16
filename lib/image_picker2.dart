import 'image_picker2_platform_interface.dart';

enum PickerMediaType { image, video, any }

class ImagePicker2 {
  /// Pick multiple images/videos with a specific limit, quality and max width
  static Future<List<String>?> pickMedia({
    required int limit,
    PickerMediaType type = PickerMediaType.image,
    int? maxWidth,
    int? quality,
  }) {
    return ImagePicker2Platform.instance.pickMedia(
      limit: limit,
      type: type,
      maxWidth: maxWidth,
      quality: quality,
    );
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
