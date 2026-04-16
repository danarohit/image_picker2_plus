# image_picker2_plus

A modern, **zero-permission** Flutter plugin for picking images and videos with a strict user-defined selection limit. Powered by the native **Android Photo Picker** (`MediaStore.ACTION_PICK_IMAGES`) and **iOS PHPicker** — no storage permissions required.

[![pub package](https://img.shields.io/pub/v/image_picker2_plus.svg)](https://pub.dev/packages/image_picker2_plus)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Platform](https://img.shields.io/badge/platform-android%20%7C%20ios-blue.svg)](https://pub.dev/packages/image_picker2_plus)

---

## ✨ Features

- 📸 **Pick images and videos** with a single, unified API
- 🔢 **User-defined limit** — strictly enforced at the OS level
- 🚫 **Zero permissions required** — uses Android Photo Picker & iOS PHPicker
- 🗜️ **Built-in compression** — configure `maxWidth` and `quality` for images
- 🎯 **Type filtering** — pick `image`, `video`, or `any`
- ⬛ **Limit-reached visual** — native OS grays out unselectable items when limit is met
- 📱 **Android 11+** & **iOS 14+** supported — with fallback for older devices

---

## 📦 Installation

Add this to your `pubspec.yaml`:

```yaml
dependencies:
  image_picker2_plus: ^1.0.2
```

Then run:
```bash
flutter pub get
```

---

## 🚀 Quick Start

```dart
import 'package:image_picker2_plus/image_picker2.dart';

// Pick up to 3 images
final List<String>? images = await ImagePicker2.pickMedia(
  limit: 3,
  type: PickerMediaType.image,
  maxWidth: 1200,
  quality: 85,
);

// Pick up to 2 videos
final List<String>? videos = await ImagePicker2.pickMedia(
  limit: 2,
  type: PickerMediaType.video,
);
```

---

## 📖 API Reference

### `ImagePicker2.pickMedia`

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `limit` | `int` | **required** | Maximum number of items to select |
| `type` | `PickerMediaType` | `image` | `image`, `video`, or `any` |
| `maxWidth` | `int?` | null | Max width in pixels (images only) |
| `quality` | `int?` | null | JPEG quality 1-100 (images only) |

**Returns:** `Future<List<String>?>` - list of temporary file paths, or `null` if cancelled.

### `PickerMediaType`

```dart
enum PickerMediaType { image, video, any }
```

### Legacy API (backwards compatible)

```dart
final List<String>? images = await ImagePicker2.pickImages(
  limit: 5,
  maxWidth: 1080,
  quality: 90,
);
```

---

## 🔒 Permissions

**None required!** This plugin uses:

| Platform | API Used | Permission Needed |
|----------|----------|------------------|
| Android | `MediaStore.ACTION_PICK_IMAGES` | None |
| iOS | `PHPickerViewController` | None |

The system picker runs in a **separate process** owned by the OS, so your app never touches the gallery directly.

---

## 📱 Platform Support

| Platform | Min Version | Picker API |
|----------|-------------|------------|
| Android | API 24+ | `ACTION_PICK_IMAGES` with fallback to `ACTION_GET_CONTENT` |
| iOS | iOS 14+ | `PHPickerViewController` |

---

## 🔧 How Selection Limit Works

- **Android**: The OS enforces the limit. Once reached, other items are visually disabled.
- **iOS**: `PHPickerConfiguration.selectionLimit` locks the picker once the limit is reached.
- **App-level guard**: Even if the OS allows more (on some OEM devices), the plugin always trims the result to your `limit`.

---

## 📝 Example

See the full example in the `/example` folder.

```dart
final result = await ImagePicker2.pickMedia(
  limit: 5,
  type: PickerMediaType.image,
  maxWidth: 1920,
  quality: 80,
);

if (result != null) {
  for (final path in result) {
    print('Selected: $path');
  }
}
```

---

## 🐛 Issues & Contributions

Found a bug or have a feature request?
👉 [Open an issue on GitHub](https://github.com/Roshandudhat/image_picker2/issues)

Pull requests are welcome!

---

## 📄 License

MIT License - see [LICENSE](LICENSE) for details.

---

Made with ❤️ by [Roshan Dudhat](https://github.com/Roshandudhat)
