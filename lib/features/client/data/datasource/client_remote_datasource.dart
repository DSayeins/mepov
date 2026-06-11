import 'package:dio/dio.dart';
import 'package:mepov/cores/models/client.dart';
import 'package:mepov/cores/network/api_endpoints.dart';

class ClientRemoteDatasource {
  ClientRemoteDatasource({required Dio dio}) : _dio = dio;

  final Dio _dio;

  Future<Client> create(Client client) async {
    final response = await _dio.post(ApiEndpoints.clientStore, data: client.toMap());
    return Client.fromMap(response.data['data'] as Map<String, dynamic>);
  }

  Future<Client> update(Client client) async {
    final response = await _dio.put(ApiEndpoints.clientUpdate(client.id), data: client.toMap());
    return Client.fromMap(response.data['data'] as Map<String, dynamic>);
  }

  Future<void> delete(String id) async {
    await _dio.delete(ApiEndpoints.clientDestroy(id));
  }
}
