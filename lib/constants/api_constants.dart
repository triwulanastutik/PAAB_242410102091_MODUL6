class ApiConstants {
  static const String baseUrl = 'https://car-rental-api-silk.vercel.app/api';

  static const String login = '$baseUrl/auth/login';
  static const String register = '$baseUrl/auth/register';
  static const String me = '$baseUrl/auth/me';
  static const String refresh = '$baseUrl/auth/refresh';
  static const String logout = '$baseUrl/auth/logout';

  static const String cars = '$baseUrl/cars';
  static const String bookings = '$baseUrl/bookings';
  static const String payments = '$baseUrl/payments';
}
