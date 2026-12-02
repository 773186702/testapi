class ApiConstants {
  // Live FastAPI Base URL
  static const String baseUrl = 'https://my-python-api-qucf.onrender.com';

  // Timeouts (higher timeout to handle Render cold-starts)
  static const Duration connectTimeout = Duration(seconds: 45);
  static const Duration receiveTimeout = Duration(seconds: 45);

  // Auth Endpoints
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String me = '/auth/me';

  // Products CRUD Endpoints
  static const String products = '/products/';
}
