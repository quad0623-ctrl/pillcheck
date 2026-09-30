/// Store listing & legal URLs (override at build time if needed).
abstract final class AppConfig {
  static const privacyPolicyUrl = String.fromEnvironment(
    'PILLCHECK_PRIVACY_URL',
    defaultValue: '',
  );

  static const supportEmail = String.fromEnvironment(
    'PILLCHECK_SUPPORT_EMAIL',
    defaultValue: 'quad0623@gmail.com',
  );

  /// Identifiable drugs per partner catalog (classifier codes.json).
  static const int catalogIdentifiableCount = 4519;
}
