import 'package:dio/dio.dart';

class ApiResponse {
  ApiResponse(Response<dynamic> response)
      : success = (response.data as Map<String, dynamic>)['success'] as bool? ?? false,
        message = (response.data as Map<String, dynamic>)['message'] as String? ?? '',
        data = (response.data as Map<String, dynamic>)['data'] as Map<String, dynamic>?,
        errors = ((response.data as Map<String, dynamic>)['errors'] as Map<String, dynamic>?)?.map(
          (key, value) => MapEntry(key, List<String>.from(value as List)),
        );

  final bool success;
  final String message;
  final Map<String, dynamic>? data;
  final Map<String, List<String>>? errors;
}
