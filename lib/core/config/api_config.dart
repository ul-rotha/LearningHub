class ApiConfig {
  static const isDevelopment = true;
  static const developmentBaseUrl = 'http://localhost:5238/api/';
  static const productionBaseUrl = 'https://your-api-host/api/';

  static String get baseUrl => isDevelopment ? developmentBaseUrl : productionBaseUrl;

  static Uri get baseUri => Uri.parse(baseUrl);
}
