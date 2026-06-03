import 'package:dio/dio.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/credential.dart';
import 'package:mepov/cores/network/api_endpoints.dart';
import 'package:mepov/cores/network/api_response.dart';

class AuthRemoteDatasource {
  AuthRemoteDatasource({required Dio dio}) : _dio = dio;

  final Dio _dio;

  Future<String> login(Credential credential) async {
    final response = await _dio.post<Map<String, dynamic>>(ApiEndpoints.login, data: credential.toMap());
    final api = ApiResponse(response);

    if (!api.success) throw ServerFailure(message: api.message);

    final token = api.data?['token'] as String?;
    if (token == null) throw const ServerFailure(message: AppTexts.authTokenMissing);

    return token;
  }

  Future<void> logout() => _dio.delete(ApiEndpoints.logout);
}
