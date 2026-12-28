# App Store / Google Play compliance review

Review for issue #99, using the [app-store-compliance](https://github.com/mjmirza/app-store-compliance) playbook's pre-submission guard (rule pack v2.5.4, sources verified up to 2026-11-26). Re-run it before each store submission:

```bash
bash ~/.claude/hooks/app-store-compliance-guard.sh .
```

## Scanner findings

| Pattern | Platform | Severity | Status |
|---|---|---|---|
| FLUTTER-/APPLE-PRIVACY-MANIFEST-MISSING | iOS | Critical | **Fixed.** `ios/Runner/PrivacyInfo.xcprivacy`: no tracking, no collected data, UserDefaults reason `CA92.1` (shared_preferences). Added to the Runner target's resources. |
| APPLE-EXPORT-COMPLIANCE-MISSING | iOS/macOS | High | **Fixed.** `ITSAppUsesNonExemptEncryption = false` in both `Info.plist` files (HTTPS via the OS only). |
| APPLE-5.1.1 / GOOGLE-MISSING-PRIVACY-POLICY | Both | High | **Fixed in code.** `PRIVACY.md` plus a Privacy policy button in the app bar. Still to do: paste the URL into App Store Connect and the Play Console listing (the Google check stays flagged until it sees a listing). |
| APPLE-PRIVACY-NUTRITION-LABELS | iOS | High | **Fixed.** Covered by the manifest; answer "Data Not Collected" in App Store Connect. |
| ANDROID-R8-OPTIMIZATION-MISSING | Android | High | **Fixed.** `isMinifyEnabled`/`isShrinkResources` set explicitly (Flutter already enabled them by default). |
| BOTH-PLACEHOLDER | Both | High | **Fixed.** The Web Reader hint no longer says `https://example.com`. |
| APPLE-2.1-STAGING-BACKEND | iOS | Critical | **False positive.** `docker-compose.yml` healthcheck hitting `127.0.0.1` inside the web container; not in any app build. |
| WEB-LOCAL-STORAGE | Web | High | **False positive.** `web/tts_bridge.js` stores only voice and speed, no personal data. |
| APPLE-2.3-AGE-RATING-2026 | iOS | Medium | Manual: answer the 2026 age-rating questions in App Store Connect. The Web Reader opens arbitrary sites, so answer "unrestricted web access" accordingly. |
| GOOGLE-12-TESTER-RULE | Android | Medium | Manual: a new personal Play account needs 12 testers for 14 days of closed testing. |

## Manual checks

Recorded in `.app-review-readiness.json` (read by the guard).

- **Not applicable:** demo account, live backend, account deletion, in-app purchases (no accounts, backend or IAP).
- **Open:** review notes (say the first speak downloads the model, use Wi-Fi), screenshots of the shipping build, privacy labels / Data safety form answered as "no data collected" to match runtime.

## Worth checking before submission

- **Guideline 4.2 (minimum functionality)** and **4.3 (spam):** TTS readers are a crowded category; lead the listing with what is different (fully on-device, offline after first download, two models).
- **Large first-run download** (~350 MB Kokoro): explain it in review notes and the listing so the reviewer does not read a long wait as a hang.
- **Android developer verification** (global from 2027-01-01) and **Play trader status** (EEA/UK, 2027-02-01) are account-level tasks in the Play Console.
- **EU AI Act transparency:** synthetic speech output may need a disclosure that audio is AI-generated; consider labelling saved audio or the player.
