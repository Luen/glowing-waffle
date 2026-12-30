# Privacy Policy

_Last updated: 28 December 2026_

Waffle reads text aloud with a speech model that runs entirely on your device (or in your browser). It has no accounts, no analytics, no advertising and no server of its own.

## What the app collects

Nothing. The app does not collect, store on a server, sell or share any personal data, and it does not track you across apps or websites.

## What stays on your device

- **Text you enter or pages you open** are turned into speech on your device and are not sent anywhere.
- **Settings** (chosen model, voice and speed) are kept in the platform's local storage (NSUserDefaults, SharedPreferences, or the browser's localStorage) and never leave the device.
- **Saved audio** is written only where you choose (Downloads folder, share sheet, or browser download).

## Network requests the app makes

- **Speech model download.** On first use, the native apps download the selected open-source model from GitHub (`github.com/k2-fsa/sherpa-onnx` releases). The web app loads the Kokoro model and `kokoro-js` library from public CDNs (jsDelivr, Hugging Face). These are ordinary file downloads; the hosts see your IP address and standard request headers as with any web request, under their own privacy policies. No text you enter is sent.
- **Web Reader tab.** When you open a URL, the app loads that page like a browser does. The site you visit sees the request under its own privacy policy.

## Children

The app does not knowingly collect information from anyone, including children under 13.

## Changes

Changes to this policy are published in this file, with the date above updated.

## Contact

Questions: open an issue at https://github.com/Luen/glowing-waffle/issues or email luenwarneke+waffle@gmail.com.
