import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../constants/api_constants.dart';
import 'api_exception.dart';

class ApiClient {
  final http.Client _client;

  ApiClient(this._client);

  Future<dynamic> get(String endpoint, {String? token}) async {
    return _sendRequest(method: 'GET', endpoint: endpoint, token: token);
  }

  Future<dynamic> post(
    String endpoint, {
    Map<String, dynamic>? body,
    String? token,
  }) async {
    return _sendRequest(
      method: 'POST',
      endpoint: endpoint,
      body: body,
      token: token,
    );
  }

  Future<dynamic> put(
    String endpoint, {
    Map<String, dynamic>? body,
    String? token,
  }) async {
    return _sendRequest(
      method: 'PUT',
      endpoint: endpoint,
      body: body,
      token: token,
    );
  }

  Future<dynamic> delete(String endpoint, {String? token}) async {
    return _sendRequest(method: 'DELETE', endpoint: endpoint, token: token);
  }

  Future<dynamic> _sendRequest({
    required String method,
    required String endpoint,
    Map<String, dynamic>? body,
    String? token,
  }) async {
    try {
      final uri = Uri.parse('${ApiConstants.baseUrl}$endpoint');

      final headers = <String, String>{
        'Accept': ApiConstants.accept,
        'Content-Type': ApiConstants.contentType,
      };

      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }

      late http.Response response;

      switch (method) {
        case 'GET':
          response = await _client
              .get(uri, headers: headers)
              .timeout(ApiConstants.connectionTimeout);
          break;

        case 'POST':
          response = await _client
              .post(
                uri,
                headers: headers,
                body: body == null ? null : jsonEncode(body),
              )
              .timeout(ApiConstants.connectionTimeout);
          break;

        case 'PUT':
          response = await _client
              .put(
                uri,
                headers: headers,
                body: body == null ? null : jsonEncode(body),
              )
              .timeout(ApiConstants.connectionTimeout);
          break;

        case 'DELETE':
          response = await _client
              .delete(uri, headers: headers)
              .timeout(ApiConstants.connectionTimeout);
          break;

        default:
          throw ArgumentError('Unsupported HTTP method: $method');
      }

      return _handleResponse(response);
    } on SocketException {
      throw const ApiException(
        message: 'تعذر الاتصال بالخادم. تحقق من اتصال الإنترنت.',
      );
    } on TimeoutException {
      throw const ApiException(message: 'انتهت مهلة الاتصال بالخادم.');
    } on FormatException {
      throw const ApiException(
        message: 'استجابة الخادم ليست بصيغة JSON صحيحة.',
      );
    } on http.ClientException {
      throw const ApiException(message: 'حدث خطأ أثناء الاتصال بالخادم.');
    }
  }

  dynamic _handleResponse(http.Response response) {
    final dynamic data;

    if (response.body.isEmpty) {
      data = null;
    } else {
      data = jsonDecode(response.body);
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return data;
    }

    final message = data is Map<String, dynamic>
        ? data['message']?.toString() ?? 'حدث خطأ غير متوقع.'
        : 'حدث خطأ غير متوقع.';

    throw ApiException(
      message: message,
      statusCode: response.statusCode,
      errors: data is Map<String, dynamic> ? data['errors'] : null,
    );
  }
}
