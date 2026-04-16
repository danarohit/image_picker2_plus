import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker2_plus/image_picker2.dart';
import 'package:image_picker2_plus/image_picker2_method_channel.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  MethodChannelImagePicker2 platform = MethodChannelImagePicker2();
  const MethodChannel channel = MethodChannel('image_picker2');

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      (MethodCall methodCall) async {
        if (methodCall.method == 'pickMedia') {
          return <String>['/tmp/a.jpg', '/tmp/b.jpg'];
        }
        return null;
      },
    );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null);
  });

  test('pickMedia returns list of paths', () async {
    final result = await platform.pickMedia(
      limit: 2,
      type: PickerMediaType.image,
    );

    expect(result, isNotNull);
    expect(result, hasLength(2));
    expect(result!.first, '/tmp/a.jpg');
  });
}
