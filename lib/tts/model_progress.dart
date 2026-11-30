import 'package:flutter/foundation.dart';

/// Progress of the on-device model download (0.0 - 1.0), or `null` when no
/// download is running.
///
/// The native engine updates this while it fetches the Kokoro model on first
/// run; the UI listens to show a progress indicator. It stays `null` on
/// platforms that do not download (web), so shared widgets can use it safely.
final ValueNotifier<double?> modelDownloadProgress =
    ValueNotifier<double?>(null);
