# Store listing drafts

Paste-ready text and form answers for App Store Connect and the Play Console.
Drafted against 1.0.9; version and build updated for 1.0.12. The number after each field is the store's limit.
Recheck this file whenever a feature, model or network request changes.

## Before pasting

- [x] Fix the Kokoro download (#110) and ship a new build. The one to submit is
      1.0.13, which also fixes the iPad share menu (#112), uses the iOS 27 SDK
      (#106) and shows its build number (#121).
      Do not submit build 16; it cannot install the default model.
- [ ] Run the submitted build on a real iPhone, including once in airplane mode
      after the model download. The text below promises offline speech.
- [x] Upload the screenshots in `docs/branding/screenshots/app-store/` to App Store
      Connect (done for 1.0.12: five iPhone, five iPad).
- [x] License Waffle under GPL-3.0-or-later, because native builds link espeak-ng.
- [ ] Accept or remove the remaining App Store and GPL risk (#32).

The app is not offered in mainland China. App Store Connect still shows notices
about a security assessment and an AI content declaration for that region; they
only matter if it is switched on.

## Apple App Store

**Name** (30)

```text
Waffle: Text to Speech
```

**Subtitle** (30)

```text
Reads aloud, on your device
```

**Promotional text** (170)

```text
Paste some text or open a web page and listen. Waffle makes the speech on your device, with no account and no ads. Download a voice model once, then listen offline.
```

**Description** (4000)

```text
Waffle reads text and web pages aloud, using natural-sounding AI voices that run on your own device.

The text you enter isn't uploaded to be turned into speech, and there is no account to create.

LISTEN TO TEXT
Paste or type anything, choose a voice and press Play.

LISTEN TO WEB PAGES
Open a page in Web Reader and Waffle picks out the main text and reads it to you.

CHOOSE YOUR VOICE
• Kokoro: 20 English voices, about a 350 MB download
• Kitten: 8 English voices, about a 25 MB download
• Speed from 0.5x to 2x

KEEP THE AUDIO
Save what you're listening to as a WAV file and share it or store it where you like.

PRIVATE BY DESIGN
• Speech is made on your device
• No account, ads or tracking
• Pasted text can be read offline once a voice model is installed

BEFORE YOU START
Waffle downloads a voice model the first time you use it. Wi-Fi is recommended. Web pages need an internet connection to load. Voices are in English and are computer generated. Longer text takes more time to prepare, and speed depends on your device.
```

**Keywords** (100, no spaces; words already in the name and subtitle are left out)

```text
tts,voice,reader,read,article,web,page,offline,private,audio,listen,wav,speak,narrator,natural
```

**What's New**: not shown for a first release.

| Field | Answer |
| --- | --- |
| Primary / secondary category | Productivity / Utilities |
| Version | `1.0.12` (it must match the build) |
| Build | 18, or a newer one from TestFlight |
| Copyright | `2026 Luen Warneke` |
| Price | Free |
| Support URL | `https://github.com/Luen/glowing-waffle/issues` |
| Marketing URL (optional) | `https://waffle.luenwarneke.com` (the web version). It shows a Cloudflare check to automated visitors, so leave it out if that is a concern |
| Privacy Policy URL | `https://github.com/Luen/glowing-waffle/blob/main/PRIVACY.md` |
| Sign-in required for review | No |
| Third-party content | Yes: Web Reader shows pages the user chooses. The owner has to confirm the rights statement. |
| Export compliance | Already answered in the build (`ITSAppUsesNonExemptEncryption = false`) |

### App Privacy

Answer **No, we do not collect data from this app**. The label becomes
"Data Not Collected".

| What the app does | Why it isn't collection |
| --- | --- |
| Turns text into speech | Happens on the device; the text is never sent |
| Remembers model, voice and speed | Stored on the device only |
| Downloads a model from GitHub | An ordinary file request; no user content or identifier is added. GitHub sees the IP address, as `PRIVACY.md` says |
| Loads pages in Web Reader | The user is browsing the open web, and the app gets nothing back from those sites |

Tracking: **No**.

### Age rating

Expected result: **16+**, because Web Reader can open any address.

| Question | Answer |
| --- | --- |
| Unrestricted web access | **Yes** |
| Parental controls, age assurance | No |
| User-generated content, messaging or chat, advertising | No |
| Violence, sexual content, profanity, horror, drugs, gambling, contests, loot boxes | None / No |
| Medical or wellness content | None / No |
| Made for Kids | No |

### Review notes (4000)

```text
Waffle reads text and web pages aloud. Speech is generated on the device. There is no account, sign-in, in-app purchase or advertising, so no demo account is needed.

FIRST RUN: A VOICE MODEL MUST BE DOWNLOADED
The app does not include a voice model, which keeps the app small. Play stays disabled until one is installed. Please use Wi-Fi.

Quickest way to test:
1. Open the Text tab. In the Model menu, choose "Kitten nano 15M (~25 MB)".
2. On the "Voice model needed" card, tap "Download model". Wait for the card to disappear. A progress bar shows downloading, then unpacking.
3. Enter some text, for example: The quick brown fox jumps over the lazy dog.
4. Tap Play. The first sentence can take a moment to prepare.
5. Tap Save WAV to export the same speech through the share sheet.

The default model, Kokoro 82M, is about 350 MB. It works the same way and offers 20 voices, but takes longer to download and unpack.

WEB READER
Open the Web Reader tab, enter a web address and tap Go. When the page has loaded, tap "Extract & Read". This tab can open any website, so we declared unrestricted web access in the age rating.

OFFLINE USE
After a model is installed, the Text tab works in airplane mode.

NETWORK USE
The app downloads the model files from GitHub (github.com/k2-fsa/sherpa-onnx) and loads the pages the user opens. The model files are data, not executable code, and each download is checked against a fixed checksum. Text entered by the user is not sent anywhere.

The privacy policy opens from the shield icon at the top of the app.
```

App Review also needs a contact name, phone number and email. The owner enters
those; do not put them in this public repository.

## Google Play

**App name** (30)

```text
Waffle: Text to Speech
```

**Short description** (80)

```text
Listen to text and web pages with AI voices that run on your device.
```

**Full description** (4000)

```text
Waffle reads text and web pages aloud, using natural-sounding AI voices that run on your own device.

The text you enter isn't uploaded to be turned into speech, and there is no account to create.

LISTEN TO TEXT
Paste or type anything, choose a voice and press Play.

LISTEN TO WEB PAGES
Open a page in Web Reader and Waffle picks out the main text and reads it to you.

CHOOSE YOUR VOICE
• Kokoro: 20 English voices, about a 350 MB download
• Kitten: 8 English voices, about a 25 MB download
• Speed from 0.5x to 2x

KEEP THE AUDIO
Save what you're listening to as a WAV file and share it or store it where you like.

PRIVATE BY DESIGN
• Speech is made on your device
• No account, ads or tracking
• Pasted text can be read offline once a voice model is installed

BEFORE YOU START
Waffle downloads a voice model the first time you use it. Wi-Fi is recommended. Web pages need an internet connection to load. Voices are in English and are computer generated. Longer text takes more time to prepare, and speed depends on your device. A 64-bit ARM device is required.
```

**Release notes** (500)

```text
First release. Listen to text and web pages with voices that run on your device, and save the speech as a WAV file.
```

| Field | Answer |
| --- | --- |
| Category | Productivity |
| Icon | `docs/branding/store/play-icon-512.png` |
| Feature graphic | `docs/branding/store/play-feature-graphic-1024x500.png` |
| Privacy policy | Same URL as Apple |
| Website (optional) | `https://waffle.luenwarneke.com` |
| Contact email | Public on the listing; the owner chooses it |

### App content

| Form | Answer |
| --- | --- |
| App access | All functionality is available without special access |
| Ads | No ads |
| Target audience | 16–17 and 18+ (matches the Apple rating; not designed for children) |
| Content rating | Utility or other app. No violence, sexual content, language, drugs or gambling; no user interaction, location sharing or purchases. If asked about open internet access, answer yes because of Web Reader |
| Data safety | Collects or shares required user data types: **No** |
| News, health, financial, government app | No |
| Advertising ID | No |

If a Play reviewer needs instructions, use the Apple review notes. On Android,
Save WAV also opens the share sheet.

**Data safety reasoning:** text is processed only on the device, and Google
exempts web views where the user browses the open web. The model download sends
no user content.

**AI-generated content:** Google requires apps that generate content with AI to
have in-app reporting. Its policy does not say whether plain text-to-speech
counts. Since 1.0.11 the Feedback button in the app bar links to a GitHub issue
and an email address. Google has not confirmed that this is enough.

## Screenshots

Use the submitted build, in this order. Captions are optional.

1. Text tab with a short paragraph, playing: *Paste it. Hear it.*
2. Web Reader with a page you have permission to show: *Listen to web pages*
3. The voice menu open: *Pick a voice you like*
4. The share sheet after Save WAV: *Keep the audio*
5. Text tab in dark mode: *Your text stays on your device*

| Store | Size |
| --- | --- |
| iPhone 6.9" | 1320 × 2868 (1290 × 2796 also accepted) |
| iPad 13" | 2064 × 2752 (2048 × 2732 also accepted). Required, as the app supports iPad |
| Play phone | At least 2; 1080 × 1920 is safe |

Apple does not accept transparency. App Store Connect requires the 6.1"/6.3"
iPhone size, but fills it by scaling down the 6.9" set, so that set is enough.

## Sources

- [Apple: age rating values](https://developer.apple.com/help/app-store-connect/reference/app-information/age-ratings-values-and-definitions/)
- [Apple: screenshot specifications](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications/)
- [Google: Data safety](https://support.google.com/googleplay/android-developer/answer/10787469?hl=en)
- [Google: AI-generated content policy](https://support.google.com/googleplay/android-developer/answer/14094294?hl=en)
