import 'package:dio/dio.dart';
import 'failures.dart';

/// Converts any caught error (including [DioException] and [Failure]) into a
/// clean, user-friendly message without exposing raw stack/technical details.
String friendlyErrorMessage(
  Object error, {
  String fallback = 'Something went wrong. Please try again.',
}) {
  if (error is Failure) {
    return error.message.isNotEmpty ? error.message : fallback;
  }

  if (error is DioException) {
    if (error.error is Failure) {
      final msg = (error.error as Failure).message;
      if (msg.isNotEmpty) return msg;
    }

    final data = error.response?.data;
    if (data is Map) {
      final rawMsg = data['message'];
      if (rawMsg is List && rawMsg.isNotEmpty) {
        return rawMsg.first.toString();
      }
      if (rawMsg is String && rawMsg.trim().isNotEmpty) {
        return rawMsg.trim();
      }
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Connection timed out. Please try again.';
      case DioExceptionType.connectionError:
        return 'No internet connection. Please check your network.';
      case DioExceptionType.cancel:
        return 'Request was cancelled.';
      case DioExceptionType.badResponse:
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
      default:
        final msg = error.message;
        if (msg != null &&
            msg.trim().isNotEmpty &&
            !msg.contains('DioException') &&
            !msg.contains('SocketException')) {
          return msg.trim();
        }
        return fallback;
    }
  }

  final raw = error.toString().replaceFirst(RegExp(r'^Exception:\s*'), '').trim();
  if (raw.isEmpty ||
      raw.contains('DioException') ||
      raw.contains('SocketException') ||
      raw.contains('ClientException') ||
      raw.contains('HttpException') ||
      raw.contains('FormatException') ||
      raw.contains('TypeError') ||
      raw.contains('Instance of')) {
    return fallback;
  }
  return raw;
}
