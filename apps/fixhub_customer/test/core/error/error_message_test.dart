import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fixhub_customer/core/error/error_message.dart';
import 'package:fixhub_customer/core/error/failures.dart';

void main() {
  group('friendlyErrorMessage', () {
    test('extracts Failure message from DioException.error', () {
      final err = DioException(
        requestOptions: RequestOptions(path: '/bookings'),
        type: DioExceptionType.badResponse,
        error: const ServerFailure(message: 'Slot is no longer available'),
      );

      expect(friendlyErrorMessage(err), 'Slot is no longer available');
    });

    test('extracts backend message from DioException.response.data', () {
      final err = DioException(
        requestOptions: RequestOptions(path: '/auth/send-otp'),
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: RequestOptions(path: '/auth/send-otp'),
          statusCode: 429,
          data: {'message': 'Too many OTP requests. Please wait.'},
        ),
      );

      expect(friendlyErrorMessage(err), 'Too many OTP requests. Please wait.');
    });

    test('returns friendly message for connectionError and hides raw DioException', () {
      final err = DioException(
        requestOptions: RequestOptions(path: '/bookings'),
        type: DioExceptionType.connectionError,
      );

      expect(
        friendlyErrorMessage(err),
        'No internet connection. Please check your network.',
      );
      expect(friendlyErrorMessage(err).contains('DioException'), isFalse);
    });

    test('falls back when given raw technical exception text', () {
      final err = Exception('SocketException: Failed host lookup');
      expect(
        friendlyErrorMessage(err, fallback: 'Unable to load data.'),
        'Unable to load data.',
      );
    });
  });
}

