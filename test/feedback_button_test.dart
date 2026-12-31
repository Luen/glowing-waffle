import 'package:flutter_test/flutter_test.dart';
import 'package:glowing_waffle/app_version.dart';
import 'package:glowing_waffle/widgets/app_title.dart';
import 'package:glowing_waffle/widgets/feedback_button.dart';
import 'package:glowing_waffle/widgets/privacy_policy_button.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late List<Uri> opened;

  Future<void> openDialog(WidgetTester tester, {bool opens = true}) async {
    opened = [];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          appBar: AppBar(
            title: const AppTitle(),
            actions: [
              FeedbackButton(
                openUrl: (uri) async {
                  opened.add(uri);
                  return opens;
                },
              ),
              const PrivacyPolicyButton(),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.byTooltip('Feedback and source code'));
    await tester.pumpAndSettle();
  }

  testWidgets('offers an issue or an email for bugs and feature requests',
      (tester) async {
    await openDialog(tester);

    expect(find.textContaining('bug'), findsOneWidget);
    expect(find.textContaining('feature'), findsOneWidget);
    expect(find.text(kFeedbackEmail), findsOneWidget);
  });

  testWidgets('opens the source repository', (tester) async {
    await openDialog(tester);
    await tester.tap(find.text('View source on GitHub'));
    await tester.pumpAndSettle();

    expect(opened.single.toString(), 'https://github.com/Luen/glowing-waffle');
  });

  testWidgets('opens the new issue page', (tester) async {
    await openDialog(tester);
    await tester.tap(find.text('Submit an issue'));
    await tester.pumpAndSettle();

    expect(
      opened.single.toString(),
      'https://github.com/Luen/glowing-waffle/issues/new',
    );
  });

  testWidgets('starts an email that names the app version', (tester) async {
    await openDialog(tester);
    await tester.tap(find.text('Send an email'));
    await tester.pumpAndSettle();

    final uri = opened.single;
    expect(uri.scheme, 'mailto');
    expect(Uri.decodeComponent(uri.path), kFeedbackEmail);
    expect(uri.queryParameters['subject'], 'Waffle $kVersionLabel feedback');
    // Mail apps disagree on whether a bare "+" is a plus or a space.
    expect(uri.toString(), isNot(contains('+')));
  });

  testWidgets('shows the address when nothing can open it', (tester) async {
    await openDialog(tester, opens: false);
    await tester.tap(find.text('Send an email'));
    await tester.pumpAndSettle();

    expect(find.text('Could not open $kFeedbackEmail'), findsOneWidget);
  });

  testWidgets('fits a narrow phone', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await openDialog(tester);

    expect(tester.takeException(), isNull);
  });
}
