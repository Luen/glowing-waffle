import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glowing_waffle/app_version.dart';
import 'package:glowing_waffle/widgets/app_title.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('kAppVersion is a dotted release name', () {
    expect(kAppVersion, matches(RegExp(r'^\d+\.\d+\.\d+$')));
  });

  test('kAppVersion matches the pubspec version name', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final match =
        RegExp(r'^version:\s*([^\s+]+)', multiLine: true).firstMatch(pubspec);
    expect(match, isNotNull, reason: 'pubspec.yaml must declare version:');
    final name = match!.group(1)!;
    expect(
      kAppVersion,
      name,
      reason: 'Bump lib/app_version.dart with the pubspec version name '
          'when tagging a release',
    );
  }, skip: !File('pubspec.yaml').existsSync());

  // CI runs this without a build number; `flutter test
  // --dart-define=BUILD_NUMBER=19` covers a store build.
  testWidgets('the title shows the version and any store build number',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(appBar: AppBar(title: const AppTitle()))),
    );

    const build = String.fromEnvironment('BUILD_NUMBER');
    const expected =
        build == '' ? 'v$kAppVersion' : 'v$kAppVersion ($build)';
    expect(find.text(expected), findsOneWidget);
  });

  test('store builds pass one build number to the store and the app', () {
    final workflow = File('.github/workflows/release.yml').readAsStringSync();
    const run = r'${{ github.run_number }}';
    final forStore = '--build-number=$run'.allMatches(workflow).length;
    final forApp =
        '--dart-define=BUILD_NUMBER=$run'.allMatches(workflow).length;
    expect(forStore, greaterThan(0));
    expect(forApp, forStore);
  }, skip: !File('.github/workflows/release.yml').existsSync());
}
