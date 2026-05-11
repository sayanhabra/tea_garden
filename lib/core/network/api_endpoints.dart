// lib/core/network/endpoints.dart

class Endpoints {
  static const String baseUrl = 'http://192.168.0.165:8000/';
  // static const String baseUrl = 'http://192.168.0.165:8000/';

  // Auth endpoints
  static const String login = '${baseUrl}login/';
  static const String refreshToken = '${baseUrl}getrefreshtoken/';
  static const String register = '${baseUrl}register/';
  static const String logout = '${baseUrl}auth/logout';

  // Tea Garden endpoints
  static const String teaGardenList = '${baseUrl}reports/teagardenlist/';

  // Health Center endpoints
  static const String healthCenterList = '${baseUrl}reports/healthcenterlist/';

  // Creche endpoints
  static const String crecheList = '${baseUrl}reports/crechelist/';
}
