import 'package:dio/dio.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/helpers/app_texts.dart';

extension DioExceptionExt on DioException {
  Failure toFailure() {
    final data = response?.data as Map<String, dynamic>?;
    final message = data?['message'] as String? ?? this.message ?? AppTexts.errorConnection;

    if (response?.statusCode == 422) {
      final rawErrors = data?['errors'] as Map<String, dynamic>?;
      final errors = rawErrors?.map((key, value) => MapEntry(key, List<String>.from(value as List)));
      return ValidationFailure(message: message, errors: errors);
    }

    return ServerFailure(message: message);
  }
}
