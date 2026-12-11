import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prohome_b2c/src/core/network/api_exception.dart';

void main() {
  group('ApiException tests', () {
    test('connectionTimeout produces 408 isTimeout=true', () {
      final dioEx = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.connectionTimeout,
      );

      final ex = ApiException.fromDio(dioEx);
      expect(ex.statusCode, 408);
      expect(ex.isTimeout, isTrue);
    });

    test('badResponse with error message parses correctly', () {
      final dioEx = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: RequestOptions(path: '/test'),
          statusCode: 400,
          data: {'message': 'Parol noto‘g‘ri kiritildi'},
        ),
      );

      final ex = ApiException.fromDio(dioEx);
      expect(ex.statusCode, 400);
      expect(ex.message, 'Parol noto‘g‘ri kiritildi');
      expect(ex.isUnauthorized, isFalse);
    });

    test('401 response isUnauthorized=true', () {
      final dioEx = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: RequestOptions(path: '/test'),
          statusCode: 401,
          data: {'message': 'Sessiya tugadi'},
        ),
      );

      final ex = ApiException.fromDio(dioEx);
      expect(ex.statusCode, 401);
      expect(ex.isUnauthorized, isTrue);
    });
  });
}
