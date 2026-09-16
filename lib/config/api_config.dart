/// FastAPI base URL — set when the server is ready.
/// Example: https://your-gpu-server.example.com
class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'PILLCHECK_API_URL',
    defaultValue: 'http://127.0.0.1:8000',
  );

  static const bool useMock = bool.fromEnvironment(
    'PILLCHECK_MOCK',
    defaultValue: true,
  );
}
