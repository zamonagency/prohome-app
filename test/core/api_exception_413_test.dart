import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prohome_b2c/src/core/network/api_exception.dart';

void main() {
  test('413 (nginx hajm chegarasi) tushunarli xabar beradi', () {
    final opts = RequestOptions(path: '/real-estates');
    final e = DioException.badResponse(
      statusCode: 413,
      requestOptions: opts,
      response: Response(
        requestOptions: opts,
        statusCode: 413,
        data: '<html>413 Request Entity Too Large</html>',
      ),
    );
    final ex = ApiException.fromDio(e);
    expect(ex.statusCode, 413);
    expect(ex.message, contains('juda katta'));
  });
}
