import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class ApiResponse {
  final bool success;
  final String? message;
  final Map<String, dynamic>? data;
  final int statusCode;
  final List<dynamic>? errors;

  ApiResponse({
    required this.success,
    this.message,
    this.data,
    required this.statusCode,
    this.errors,
  });

  factory ApiResponse.fromJson(Map<String, dynamic> json, int statusCode) {
    return ApiResponse(
      success: json['success'] ?? false,
      message: json['message'],
      data: json['data'],
      statusCode: statusCode,
      errors: json['errors'],
    );
  }

  factory ApiResponse.error(String message, int statusCode) {
    return ApiResponse(
      success: false,
      message: message,
      statusCode: statusCode,
    );
  }
}

class ApiService {
  String? _token;

  void setToken(String? token) {
    _token = token;
  }

  Map<String, String> get _headers {
    final headers = <String, String>{
      'Content-Type': 'application/json',
    };
    if (_token != null) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  Future<ApiResponse> _handleResponse(http.Response response) async {
    try {
      final body = json.decode(response.body);
      return ApiResponse.fromJson(body, response.statusCode);
    } catch (e) {
      return ApiResponse.error(
        'Failed to parse server response',
        response.statusCode,
      );
    }
  }

  // Auth
  Future<ApiResponse> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    String? phone,
    String role = 'freelancer',
    String? country,
    String currency = 'ETB',
  }) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.registerUrl),
        headers: _headers,
        body: json.encode({
          'firstName': firstName,
          'lastName': lastName,
          'email': email,
          'password': password,
          'phone': phone,
          'role': role,
          'country': country,
          'currency': currency,
        }),
      );
      return _handleResponse(response);
    } catch (e) {
      return ApiResponse.error('Connection error: ${e.toString()}', 0);
    }
  }

  Future<ApiResponse> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.loginUrl),
        headers: _headers,
        body: json.encode({
          'email': email,
          'password': password,
        }),
      );
      return _handleResponse(response);
    } catch (e) {
      return ApiResponse.error('Connection error: ${e.toString()}', 0);
    }
  }

  Future<ApiResponse> getProfile() async {
    try {
      final response = await http.get(
        Uri.parse(ApiConfig.profileUrl),
        headers: _headers,
      );
      return _handleResponse(response);
    } catch (e) {
      return ApiResponse.error('Connection error: ${e.toString()}', 0);
    }
  }

  Future<ApiResponse> updateProfile(Map<String, dynamic> data) async {
    try {
      final response = await http.put(
        Uri.parse(ApiConfig.profileUrl),
        headers: _headers,
        body: json.encode(data),
      );
      return _handleResponse(response);
    } catch (e) {
      return ApiResponse.error('Connection error: ${e.toString()}', 0);
    }
  }

  // Payments
  Future<ApiResponse> initiatePayment({
    required double amount,
    String currency = 'ETB',
    String? description,
    String? payerEmail,
    String? payerName,
    String? returnUrl,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.initiatePaymentUrl),
        headers: _headers,
        body: json.encode({
          'amount': amount,
          'currency': currency,
          'description': description,
          'payerEmail': payerEmail,
          'payerName': payerName,
          'returnUrl': returnUrl,
        }),
      );
      return _handleResponse(response);
    } catch (e) {
      return ApiResponse.error('Connection error: ${e.toString()}', 0);
    }
  }

  Future<ApiResponse> verifyPayment(String txRef) async {
    try {
      final response = await http.get(
        Uri.parse(ApiConfig.verifyPaymentUrl(txRef)),
        headers: _headers,
      );
      return _handleResponse(response);
    } catch (e) {
      return ApiResponse.error('Connection error: ${e.toString()}', 0);
    }
  }

  Future<ApiResponse> getPaymentHistory({
    int page = 1,
    int limit = 20,
    String? status,
  }) async {
    try {
      String url = '${ApiConfig.paymentHistoryUrl}?page=$page&limit=$limit';
      if (status != null) url += '&status=$status';
      final response = await http.get(
        Uri.parse(url),
        headers: _headers,
      );
      return _handleResponse(response);
    } catch (e) {
      return ApiResponse.error('Connection error: ${e.toString()}', 0);
    }
  }

  // Payment Links
  Future<ApiResponse> createPaymentLink({
    required String title,
    required double amount,
    String? description,
    String currency = 'ETB',
    String? expiresAt,
    int? maxPayments,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.paymentLinksUrl),
        headers: _headers,
        body: json.encode({
          'title': title,
          'amount': amount,
          'description': description,
          'currency': currency,
          'expiresAt': expiresAt,
          'maxPayments': maxPayments,
        }),
      );
      return _handleResponse(response);
    } catch (e) {
      return ApiResponse.error('Connection error: ${e.toString()}', 0);
    }
  }

  Future<ApiResponse> getPaymentLinks({int page = 1, int limit = 20}) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.paymentLinksUrl}?page=$page&limit=$limit'),
        headers: _headers,
      );
      return _handleResponse(response);
    } catch (e) {
      return ApiResponse.error('Connection error: ${e.toString()}', 0);
    }
  }

  Future<ApiResponse> getPaymentLinkQr(String id) async {
    try {
      final response = await http.get(
        Uri.parse(ApiConfig.paymentLinkQrUrl(id)),
        headers: _headers,
      );
      return _handleResponse(response);
    } catch (e) {
      return ApiResponse.error('Connection error: ${e.toString()}', 0);
    }
  }

  Future<ApiResponse> deactivatePaymentLink(String id) async {
    try {
      final response = await http.patch(
        Uri.parse(ApiConfig.deactivateLinkUrl(id)),
        headers: _headers,
      );
      return _handleResponse(response);
    } catch (e) {
      return ApiResponse.error('Connection error: ${e.toString()}', 0);
    }
  }
}
