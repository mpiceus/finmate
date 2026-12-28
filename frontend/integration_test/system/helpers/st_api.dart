import 'package:dio/dio.dart';
import 'package:finmate_app/core/config/app_config.dart';

Future<Response<dynamic>> stGet(String path, String token) async {
  final dio = Dio(BaseOptions(
    baseUrl: AppConfig.apiBaseUrl,
    headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    validateStatus: (_) => true,
    connectTimeout: const Duration(seconds: 20),
    receiveTimeout: const Duration(seconds: 30),
  ));
  try {
    return await dio.get(path);
  } finally {
    dio.close();
  }
}

Map<dynamic, dynamic> userData(Response<dynamic> response) {
  final body = response.data as Map;
  final data = (body['data'] ?? body) as Map;
  return (data['user'] ?? data) as Map;
}
