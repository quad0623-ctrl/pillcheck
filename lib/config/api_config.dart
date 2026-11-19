/// Production ensemble API on the cloud server (api.sianlab.kr) — see deploy/cloud/README-ko.md
/// Partner API 0.11.11 (2026-10-27). CPU-only server: a photo can take over a minute.
class ApiConfig {
  /// Server processes photos one at a time; partner asks for generous timeouts.
  static const int identifyTimeoutSeconds = 150;
  static const int durCheckTimeoutSeconds = 60;
  static const String baseUrl = String.fromEnvironment(
    'PILLCHECK_API_URL',
    defaultValue: 'https://api.sianlab.kr',
  );

  static const bool useMock = bool.fromEnvironment(
    'PILLCHECK_MOCK',
    defaultValue: false,
  );

  /// Full photo — server runs detector (API 0.6).
  static const String identifyPath = String.fromEnvironment(
    'PILLCHECK_IDENTIFY_PATH',
    defaultValue: '/v1/identify',
  );

  static const String durCheckPath = String.fromEnvironment(
    'PILLCHECK_DUR_CHECK_PATH',
    defaultValue: '/v1/dur/check',
  );

  static const String durExplainPath = String.fromEnvironment(
    'PILLCHECK_DUR_EXPLAIN_PATH',
    defaultValue: '/v1/dur/explain',
  );

  static const String identifySidesPath = String.fromEnvironment(
    'PILLCHECK_IDENTIFY_SIDES_PATH',
    defaultValue: '/v1/identify_sides',
  );

  static const String multipartField = String.fromEnvironment(
    'PILLCHECK_IMAGE_FIELD',
    defaultValue: 'image',
  );

  static const String healthPath = String.fromEnvironment(
    'PILLCHECK_HEALTH_PATH',
    defaultValue: '/v1/health',
  );

  /// Optional transition header. Empty means the current unauthenticated server.
  /// A static mobile key is not a secret; server-side rate limiting is still needed.
  static const String apiKey = String.fromEnvironment(
    'PILLCHECK_API_KEY',
    defaultValue: '',
  );

  static const String apiKeyHeader = String.fromEnvironment(
    'PILLCHECK_API_KEY_HEADER',
    defaultValue: 'X-PillCheck-Key',
  );

  static const String feedbackPath = String.fromEnvironment(
    'PILLCHECK_FEEDBACK_PATH',
    defaultValue: '/v1/feedback',
  );

  /// Official 식약처 photo. Prefers `drug.image_url` when the server sends one.
  static String drugImageUrl({String? imageUrl, required String code}) {
    final base = baseUrl.replaceAll(RegExp(r'/+$'), '');
    if (imageUrl != null && imageUrl.isNotEmpty) {
      if (imageUrl.startsWith('http://') || imageUrl.startsWith('https://')) {
        return imageUrl;
      }
      final path = imageUrl.startsWith('/') ? imageUrl : '/$imageUrl';
      return '$base$path';
    }
    return '$base/v1/drug/${Uri.encodeComponent(code)}/image';
  }
}
