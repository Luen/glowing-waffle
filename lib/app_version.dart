/// Ship version shown in the app bar (web and native).
///
/// Keep in sync with the version name in [pubspec.yaml] when you tag a
/// release. There is no release-please bump here.
const String kAppVersion = '1.0.12';

/// Store build number, such as `19`; empty when the build has none.
///
/// `release.yml` passes the same number here and to `--build-number`, so it
/// matches TestFlight and Google Play. The `+N` in [pubspec.yaml] does not, so
/// web and local builds show only the version.
const String kBuildNumber = String.fromEnvironment('BUILD_NUMBER');

/// What the app shows: `v1.0.12 (19)`, or `v1.0.12` without a build number.
const String kVersionLabel = kBuildNumber == ''
    ? 'v$kAppVersion'
    : 'v$kAppVersion ($kBuildNumber)';
