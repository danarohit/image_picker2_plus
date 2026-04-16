import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'image_picker2_method_channel.dart';

import 'image_picker2.dart';

abstract class ImagePicker2Platform extends PlatformInterface {
  /// Constructs a ImagePicker2Platform.
  ImagePicker2Platform() : super(token: _token);

  static final Object _token = Object();

  static ImagePicker2Platform _instance = MethodChannelImagePicker2();

  /// The default instance of [ImagePicker2Platform] to use.
  ///
  /// Defaults to [MethodChannelImagePicker2].
  static ImagePicker2Platform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [ImagePicker2Platform] when
  /// they register themselves.
  static set instance(ImagePicker2Platform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  /// Core API that platform implementations must support.
  Future<List<String>?> pickMedia({
    required int limit,
    PickerMediaType type = PickerMediaType.image,
    int? maxWidth,
    int? quality,
  }) {
    throw UnimplementedError('pickMedia() has not been implemented.');
  }
}
