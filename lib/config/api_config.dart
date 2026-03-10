class ApiConfig {
  // Change this to your deployed backend URL
  static const String baseUrl = 'http://10.0.2.2:3000';
  static const String apiVersion = '/api/v1';
  static String get apiUrl => '$baseUrl$apiVersion';

  // Auth endpoints
  static String get registerUrl => '$apiUrl/auth/register';
  static String get loginUrl => '$apiUrl/auth/login';
  static String get profileUrl => '$apiUrl/auth/profile';

  // Payment endpoints
  static String get initiatePaymentUrl => '$apiUrl/payments/initiate';
  static String verifyPaymentUrl(String txRef) =>
      '$apiUrl/payments/verify/$txRef';
  static String get paymentHistoryUrl => '$apiUrl/payments/history';
  static String transactionUrl(String id) => '$apiUrl/payments/$id';

  // Payment link endpoints
  static String get paymentLinksUrl => '$apiUrl/payment-links';
  static String paymentLinkQrUrl(String id) =>
      '$apiUrl/payment-links/$id/qrcode';
  static String deactivateLinkUrl(String id) =>
      '$apiUrl/payment-links/$id/deactivate';
  static String payViaLinkUrl(String slug) =>
      '$apiUrl/payment-links/pay/$slug';

  // Health
  static String get healthUrl => '$baseUrl/health';
}
