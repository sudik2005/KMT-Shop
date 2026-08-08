import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../constants/app_constants.dart';
import '../utils/result.dart';

class ApiClient {
  final http.Client _client;

  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  /// Perform a GET request to [endpoint] and parse JSON response with [parser].
  Future<Result<T>> get<T>({
    required String endpoint,
    required T Function(dynamic json) parser,
    Map<String, String>? headers,
  }) async {
    final uri = Uri.parse('${AppConstants.baseUrl}$endpoint');
    try {
      final response = await _client
          .get(uri, headers: headers)
          .timeout(AppConstants.connectTimeout);

      return _handleResponse(response, parser);
    } on SocketException {
      return const Failure(NetworkException());
    } on http.ClientException catch (e) {
      return Failure(NetworkException('Network error: ${e.message}'));
    } on TimeoutException {
      return const Failure(TimeoutException());
    } catch (e) {
      return Failure(UnknownException(e.toString()));
    }
  }

  /// Perform a POST request to [endpoint] with [body].
  Future<Result<T>> post<T>({
    required String endpoint,
    required Map<String, dynamic> body,
    required T Function(dynamic json) parser,
    Map<String, String>? headers,
  }) async {
    final uri = Uri.parse('${AppConstants.baseUrl}$endpoint');
    try {
      final requestHeaders = {
        'Content-Type': 'application/json',
        ...?headers,
      };

      final response = await _client
          .post(uri, headers: requestHeaders, body: jsonEncode(body))
          .timeout(AppConstants.connectTimeout);

      return _handleResponse(response, parser);
    } on SocketException {
      return const Failure(NetworkException());
    } on http.ClientException catch (e) {
      return Failure(NetworkException('Network error: ${e.message}'));
    } on TimeoutException {
      return const Failure(TimeoutException());
    } catch (e) {
      return Failure(UnknownException(e.toString()));
    }
  }

  Result<T> _handleResponse<T>(
    http.Response response,
    T Function(dynamic json) parser,
  ) {
    final statusCode = response.statusCode;

    if (statusCode >= 200 && statusCode < 300) {
      try {
        final decoded = response.body.isNotEmpty ? jsonDecode(response.body) : null;
        return Success(parser(decoded));
      } catch (e) {
        return Failure(UnknownException('Failed to parse response: ${e.toString()}'));
      }
    }

    switch (statusCode) {
      case 401:
      case 403:
        return const Failure(UnauthorizedException('Invalid username or password.'));
      case 404:
        return const Failure(NotFoundException());
      case 500:
      case 502:
      case 503:
        return const Failure(ServerException());
      default:
        return Failure(UnknownException('HTTP error status: $statusCode'));
    }
  }
}
