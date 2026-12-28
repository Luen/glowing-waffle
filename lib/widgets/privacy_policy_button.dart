import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// Published privacy policy (PRIVACY.md). Apple 5.1.1 and Google Play both
/// require it to be reachable from inside the app, not only from the listing.
const String kPrivacyPolicyUrl =
    'https://github.com/Luen/glowing-waffle/blob/main/PRIVACY.md';

/// App bar action that opens the privacy policy in the browser.
class PrivacyPolicyButton extends StatelessWidget {
  const PrivacyPolicyButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Privacy policy',
      icon: const Icon(Icons.privacy_tip_outlined),
      onPressed: () async {
        final opened = await launchUrl(
          Uri.parse(kPrivacyPolicyUrl),
          mode: LaunchMode.externalApplication,
        );
        if (!opened && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Privacy policy: $kPrivacyPolicyUrl')),
          );
        }
      },
    );
  }
}
