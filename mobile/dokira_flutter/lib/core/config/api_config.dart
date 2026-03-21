class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'DOKIRA_API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000',
  );

  static const Duration timeout = Duration(seconds: 35);
}

