/// Production ensemble API (Tailscale Funnel) — see docs/server-overview.md
class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'PILLCHECK_API_URL',
    defaultValue: 'https://desktop-uv0oi23.tail58aa66.ts.net',
  );

  static const bool useMock = bool.fromEnvironment(
    'PILLCHECK_MOCK',
    defaultValue: true,
  );

  /// Preferred: tight crop upload (`image` field).
  static const String identifyPath = String.fromEnvironment(
    'PILLCHECK_IDENTIFY_PATH',
    defaultValue: '/v1/identify_crop',
  );

  static const String multipartField = String.fromEnvironment(
    'PILLCHECK_IMAGE_FIELD',
    defaultValue: 'image',
  );

  static const String healthPath = String.fromEnvironment(
    'PILLCHECK_HEALTH_PATH',
    defaultValue: '/v1/health',
  );
}
