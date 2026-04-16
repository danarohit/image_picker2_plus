#
# To learn more about a Podspec see http://guides.cocoapods.org/syntax/podspec.html.
# Run `pod lib lint image_picker2_plus.podspec` to validate before publishing.
#
Pod::Spec.new do |s|
  s.name             = 'image_picker2_plus'
  s.version          = '1.0.2'
  s.summary          = 'Modern zero-permission image & video picker for Flutter.'
  s.description      = <<-DESC
image_picker2_plus is a modern, zero-permission image & video picker for Flutter.
It uses PHPickerViewController under the hood and exposes a simple Dart API.
                       DESC
  s.homepage         = 'https://github.com/Roshandudhat/image_picker2'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Roshan Dudhat' => 'support@example.com' }
  s.source           = { :path => '.' }
  s.source_files = 'Classes/**/*'
  s.dependency 'Flutter'
  s.platform = :ios, '14.0'

  # Flutter.framework does not contain a i386 slice.
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version = '5.0'

  # If your plugin requires a privacy manifest, for example if it uses any
  # required reason APIs, update the PrivacyInfo.xcprivacy file to describe your
  # plugin's privacy impact, and then uncomment this line. For more information,
  # see https://developer.apple.com/documentation/bundleresources/privacy_manifest_files
  # s.resource_bundles = {'image_picker2_plus_privacy' => ['Resources/PrivacyInfo.xcprivacy']}
end
