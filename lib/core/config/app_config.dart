/// Build-time switches. Pass them with `--dart-define`.
///
/// * `USE_MOCK_API` (default `true`): the app talks to its built-in demo
///   backend, so it works with no network. Set to `false` for a real server.
/// * `SERVER_URL`: one base for both auth and expenses, e.g. the demo server
///   in `backend/` (`http://192.168.1.5:8080`).
/// * `AUTH_BASE_URL` / `API_BASE_URL`: set them apart, like the original
///   Baitoko servers (defaults below).
abstract final class AppConfig {
  static const bool useMockApi = bool.fromEnvironment('USE_MOCK_API', defaultValue: true);

  static const String _serverUrl = String.fromEnvironment('SERVER_URL');
  static const String _authUrl = String.fromEnvironment('AUTH_BASE_URL');
  static const String _apiUrl = String.fromEnvironment('API_BASE_URL');

  static const String originalAuthUrl = 'http://baitoko.com:3001';
  static const String originalApiUrl = 'https://baitoko.com/test_v0.1/expenses/web/index.php';
  static const String apiPath = '/test_v0.1/expenses/web/index.php';

  static String get authBaseUrl {
    if (_authUrl.isNotEmpty) return _strip(_authUrl);
    if (_serverUrl.isNotEmpty) return _strip(_serverUrl);
    return originalAuthUrl;
  }

  static String get apiBaseUrl {
    if (_apiUrl.isNotEmpty) return _strip(_apiUrl);
    if (_serverUrl.isNotEmpty) return '${_strip(_serverUrl)}$apiPath';
    return originalApiUrl;
  }

  /// Image links made by the built-in demo backend start with this.
  static const String mockImageBase = 'mock://baitoko';

  static String _strip(String url) => url.endsWith('/') ? url.substring(0, url.length - 1) : url;
}
