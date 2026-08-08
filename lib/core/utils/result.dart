import 'package:equatable/equatable.dart';

/// Sealed Result pattern for typed success/failure returns without throwing.
sealed class Result<T> extends Equatable {
  const Result();
}

class Success<T> extends Result<T> {
  final T data;
  const Success(this.data);

  @override
  List<Object?> get props => [data];
}

class Failure<T> extends Result<T> {
  final AppException exception;
  const Failure(this.exception);

  @override
  List<Object?> get props => [exception];
}

/// Base exception hierarchy for KMT Shop API & network handling.
abstract class AppException extends Equatable implements Exception {
  final String message;
  const AppException(this.message);

  @override
  List<Object?> get props => [message];

  @override
  String toString() => message;
}

class NetworkException extends AppException {
  const NetworkException([super.message = 'No internet connection. Please check your network.']);
}

class TimeoutException extends AppException {
  const TimeoutException([super.message = 'The request timed out. Please try again.']);
}

class UnauthorizedException extends AppException {
  const UnauthorizedException([super.message = 'Invalid username or password.']);
}

class NotFoundException extends AppException {
  const NotFoundException([super.message = 'The requested resource was not found.']);
}

class ServerException extends AppException {
  const ServerException([super.message = 'Server error occurred. Please try again later.']);
}

class UnknownException extends AppException {
  const UnknownException([super.message = 'An unexpected error occurred.']);
}
