import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The iOS plugin is shipped through both CocoaPods and Swift Package Manager.
/// The two manifests duplicate the deployment target and the MetaMapSDK
/// version, so these tests fail loudly if one is bumped without the other.
void main() {
  const pluginName = 'metamap_plugin_flutter';

  final podspec = File('ios/$pluginName.podspec');
  final packageSwift = File('ios/$pluginName/Package.swift');
  final sourcesDir = Directory('ios/$pluginName/Sources/$pluginName');
  final pubspec = File('pubspec.yaml');

  String firstMatch(String source, RegExp pattern, String label) {
    final match = pattern.firstMatch(source);
    expect(match, isNotNull, reason: 'Could not find $label');
    return match!.group(1)!;
  }

  test('both iOS manifests exist', () {
    expect(podspec.existsSync(), isTrue, reason: '${podspec.path} is missing');
    expect(packageSwift.existsSync(), isTrue,
        reason: '${packageSwift.path} is missing — Flutter looks for the '
            'SwiftPM manifest at ios/<plugin_name>/Package.swift');
  });

  test('MetaMapSDK version matches between CocoaPods and SwiftPM', () {
    final podVersion = firstMatch(
      podspec.readAsStringSync(),
      RegExp(r'''MetaMapSDK['"]\s*,\s*['"]([^'"]+)['"]'''),
      'the MetaMapSDK dependency in the podspec',
    );
    final spmVersion = firstMatch(
      packageSwift.readAsStringSync(),
      RegExp(r'from:\s*"([^"]+)"'),
      'the metamap-ios-sdk dependency in Package.swift',
    );

    expect(podVersion, spmVersion,
        reason: 'podspec pins MetaMapSDK $podVersion but Package.swift pins '
            '$spmVersion');
  });

  test('iOS deployment target matches between CocoaPods and SwiftPM', () {
    final podPlatform = firstMatch(
      podspec.readAsStringSync(),
      RegExp('''s\\.platform\\s*=\\s*:ios,\\s*['"]([^'"]+)['"]'''),
      's.platform in the podspec',
    );
    final spmPlatform = firstMatch(
      packageSwift.readAsStringSync(),
      RegExp(r'\.iOS\("([^"]+)"\)'),
      'the platforms entry in Package.swift',
    );

    expect(podPlatform, spmPlatform,
        reason: 'podspec targets iOS $podPlatform but Package.swift targets '
            'iOS $spmPlatform');
  });

  test('SwiftPM package and target are named after the plugin', () {
    final manifest = packageSwift.readAsStringSync();
    expect(manifest, contains('name: "$pluginName"'),
        reason: 'Flutter requires the package and target to be named '
            'after the plugin');
    expect(sourcesDir.existsSync(), isTrue,
        reason: '${sourcesDir.path} is missing — SwiftPM resolves target '
            'sources by convention from Sources/<target_name>');
  });

  test('CocoaPods compiles the same sources as SwiftPM', () {
    final sourceFiles = firstMatch(
      podspec.readAsStringSync(),
      RegExp(r"s\.source_files\s*=\s*'([^']+)'"),
      's.source_files in the podspec',
    );

    expect(sourceFiles, startsWith('$pluginName/Sources/$pluginName/'),
        reason: 'The podspec must build the SwiftPM sources so both '
            'dependency managers stay in sync');
  });

  test('the SwiftPM target is pure Swift', () {
    final offenders = sourcesDir
        .listSync(recursive: true)
        .whereType<File>()
        .map((file) => file.path)
        .where((path) => path.endsWith('.m') || path.endsWith('.h'))
        .toList();

    expect(offenders, isEmpty,
        reason: 'SwiftPM cannot mix Objective-C and Swift in one target');
  });

  test('the iOS pluginClass from pubspec.yaml exists in the Swift sources', () {
    final iosSection =
        pubspec.readAsStringSync().split(RegExp(r'^\s*ios:\s*$', multiLine: true)).last;
    final pluginClass = firstMatch(
      iosSection,
      RegExp(r'pluginClass:\s*(\w+)'),
      'the iOS pluginClass in pubspec.yaml',
    );

    final swift = sourcesDir
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.swift'))
        .map((file) => file.readAsStringSync())
        .join('\n');

    expect(swift, contains('class $pluginClass'),
        reason: 'pubspec.yaml registers $pluginClass but no such Swift class '
            'exists — plugin registration would fail at runtime');
  });
}
