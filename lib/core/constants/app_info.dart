/// Static, build-time facts about the app.
///
/// Kept as plain constants rather than a plugin lookup so the value is
/// available synchronously and makes no network or platform call.
class AppInfo {
  AppInfo._();

  /// Kept in step with the `version` field in pubspec.yaml.
  static const String version = '1.0.0';

  /// The `+` build number from pubspec.yaml.
  static const String build = '1';

  /// The line shown under Sign out, e.g. "Version 1.0.0".
  static const String versionLabel = 'Version $version';
}
