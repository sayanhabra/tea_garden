import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tea_garden_project/core/network/api_client.dart';
import 'package:tea_garden_project/core/network/api_endpoints.dart';
import 'package:tea_garden_project/core/network/base_api_service.dart';

final apiServiceProvider = Provider<ApiService>((ref) {
  final apiClient = ref.read(apiClientProvider);
  return ApiService(apiClient);
});

class ApiService extends BaseApiService {
  ApiService(ApiClient client) : super(client);

  // Tea Garden APIs
  Future<Response> getTeaGardens() async {
    try {
      return await get(Endpoints.teaGardenList);
    } catch (e) {
      rethrow;
    }
  }

  // Health Center APIs
  Future<Response> getHealthCenters(int teaGardenId) async {
    try {
      return await post(
        Endpoints.healthCenterList,
        data: {'tea_garden_id': teaGardenId},
      );
    } catch (e) {
      rethrow;
    }
  }

  // Health Center APIs
  Future<Response> getCrecheList(int teaGardenId) async {
    try {
      return await post(
        Endpoints.crecheList,
        data: {'tea_garden_id': teaGardenId},
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> registerUser(FormData formData) async {
    return await post(
      Endpoints.register,
      data: formData,
      options: Options(
        headers: {
          'Content-Type': 'multipart/form-data',
        },
      ),
    );
  }
}
