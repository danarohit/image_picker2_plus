import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker2/image_picker2.dart';
import 'package:image_picker2/image_picker2_platform_interface.dart';
import 'package:image_picker2/image_picker2_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockImagePicker2Platform
    with MockPlatformInterfaceMixin
    implements ImagePicker2Platform {

  @override
  Future<String?> getPlatformVersion() => Future.value('42');
}

void main() {
  final ImagePicker2Platform initialPlatform = ImagePicker2Platform.instance;

  test('$MethodChannelImagePicker2 is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelImagePicker2>());
  });

  test('getPlatformVersion', () async {
    ImagePicker2 imagePicker2Plugin = ImagePicker2();
    MockImagePicker2Platform fakePlatform = MockImagePicker2Platform();
    ImagePicker2Platform.instance = fakePlatform;

    expect(await imagePicker2Plugin.getPlatformVersion(), '42');
  });
}
