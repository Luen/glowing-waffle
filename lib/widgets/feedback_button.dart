import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_version.dart';
import 'app_title.dart';

/// Public source repository.
const String kSourceUrl = 'https://github.com/Luen/glowing-waffle';

/// Where bug reports and feature requests are filed.
const String kNewIssueUrl = '$kSourceUrl/issues/new';

/// Contact address for people without a GitHub account.
const String kFeedbackEmail = 'luenwarneke+waffle@gmail.com';

/// Opens [uri] outside the app; false when nothing could open it.
Future<bool> _openExternally(Uri uri) async {
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } on PlatformException {
    // Some platforms throw instead when no app handles the scheme.
    return false;
  }
}

/// App bar action offering the source code and ways to report a bug or ask for
/// a feature.
class FeedbackButton extends StatelessWidget {
  const FeedbackButton({super.key, this.openUrl = _openExternally});

  /// Opens a link; tests replace it to see what would be opened.
  final Future<bool> Function(Uri uri) openUrl;

  static Uri get _emailUri => Uri(
        scheme: 'mailto',
        // Some webmail handlers read a bare "+" as a space.
        path: kFeedbackEmail.replaceAll('+', '%2B'),
        // Not queryParameters: that encodes spaces as "+", which mail apps show
        // literally.
        query: 'subject=${Uri.encodeComponent(
          '${AppTitle.name} $kVersionLabel feedback',
        )}',
      );

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Feedback and source code',
      icon: const Icon(Icons.feedback_outlined),
      onPressed: () => showDialog<void>(
        context: context,
        builder: (dialogContext) {
          Widget link(IconData icon, String title, String address, Uri uri) {
            return ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(icon),
              title: Text(title),
              subtitle: Text(address),
              onTap: () {
                Navigator.of(dialogContext).pop();
                _open(context, uri, address);
              },
            );
          }

          return AlertDialog(
            scrollable: true,
            title: const Text('Feedback'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Found a bug or want a new feature? Submit an issue on '
                  'GitHub or send an email.',
                ),
                const SizedBox(height: 8),
                link(
                  Icons.bug_report_outlined,
                  'Submit an issue',
                  'github.com/Luen/glowing-waffle/issues',
                  Uri.parse(kNewIssueUrl),
                ),
                link(
                  Icons.mail_outline,
                  'Send an email',
                  kFeedbackEmail,
                  _emailUri,
                ),
                link(
                  Icons.code,
                  'View source on GitHub',
                  'github.com/Luen/glowing-waffle',
                  Uri.parse(kSourceUrl),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('Close'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _open(BuildContext context, Uri uri, String address) async {
    final opened = await openUrl(uri);
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open $address')),
      );
    }
  }
}
