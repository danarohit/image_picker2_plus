import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker2_plus/image_picker2.dart';
import 'package:image_picker2_plus/image_picker2_platform_interface.dart';
import 'package:image_picker2_plus/image_picker2_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class _MockImagePicker2Platform with MockPlatformInterfaceMixin implements ImagePicker2Platform {
  List<String>? lastLimitCalls;

  @override
  Future<List<String>?> pickMedia({
    required int limit,
    PickerMediaType type = PickerMediaType.image,
    int? maxWidth,
    int? quality,
  }) async {
    lastLimitCalls = <String>['$limit', type.name, '${maxWidth ?? ''}', '${quality ?? ''}'];
    return <String>['/tmp/file1.jpg', '/tmp/file2.jpg'];
  }
}

void main() {
  test('$MethodChannelImagePicker2 is the default instance', () {
    expect(ImagePicker2Platform.instance, isA<MethodChannelImagePicker2>());
  });

  test('pickMedia delegates to platform interface', () async {
    final _MockImagePicker2Platform fakePlatform = _MockImagePicker2Platform();
    ImagePicker2Platform.instance = fakePlatform;

    final result = await ImagePicker2.pickMedia(
      limit: 3,
      type: PickerMediaType.video,
      maxWidth: 800,
      quality: 70,
    );

    expect(result, isNotNull);
    expect(result, hasLength(2));
    expect(fakePlatform.lastLimitCalls, isNotNull);
    expect(fakePlatform.lastLimitCalls!.first, '3');
  });
}
