// This is a basic Flutter integration test.
//
// Since integration tests run in a full Flutter application, they can interact
// with the host side of a plugin implementation, unlike Dart unit tests.
//
// For more information about Flutter integration tests, please see
// https://flutter.dev/to/integration-testing


import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:image_picker2_plus/image_picker2.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('pickMedia does not throw', (WidgetTester tester) async {
    await tester.runAsync(() async {
      final List<String>? result = await ImagePicker2.pickMedia(
        limit: 1,
        type: PickerMediaType.image,
      );

      // On real devices this should either return null (cancelled)
      // or a non-empty list of paths, but most important is that
      // the call succeeds without throwing.
      expect(result, anyOf(isNull, isA<List<String>>()));
    });
  });
}
