// lib/features/auth/domain/repositories/tea_garden_repository.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';
import 'package:tea_garden_project/core/network/api_service.dart';
import 'package:tea_garden_project/core/network/error_handler.dart';
import 'package:tea_garden_project/core/shared/typedefs.dart';
import 'package:tea_garden_project/core/shared/widgets/failure.dart';
import 'package:tea_garden_project/features/auth/domain/models/creche_list_response_model.dart';
import 'package:tea_garden_project/features/auth/domain/models/health_center_model.dart';
import 'package:tea_garden_project/features/auth/domain/models/tea_garden_list_model.dart';
import 'package:dio/dio.dart';

abstract class AuthRepository {
  // Tea Garden APIs
  FutureEither<List<TeaGardenListModel>> getTeaGardens(Ref ref);

  // Health Center APIs
  FutureEither<List<HealthCenterModel>> getHealthCenters(
    Ref ref,
    int teaGardenId,
  );

  // Creche APIs
  FutureEither<List<CrecheListResponseModel>> getCrecheList(
    Ref ref,
    int teaGardenId,
  );
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl();
});

class AuthRepositoryImpl implements AuthRepository {
  @override
  FutureEither<List<TeaGardenListModel>> getTeaGardens(Ref ref) async {
    try {
      final response = await ref.read(apiServiceProvider).getTeaGardens();

      final List<TeaGardenListModel> data = (response.data as List)
          .map((e) => TeaGardenListModel.fromJson(e as Map<String, dynamic>))
          .toList();

      return right(data);
    } on DioException catch (e) {
      return left(ApiError.fromDioError(e).getFailure());
    } catch (e) {
      return left(Failure(error: 'Unexpected error occurred: ${e.toString()}'));
    }
  }

  @override
  FutureEither<List<HealthCenterModel>> getHealthCenters(
    Ref ref,
    int teaGardenId,
  ) async {
    try {
      final response =
          await ref.read(apiServiceProvider).getHealthCenters(teaGardenId);

      final List<HealthCenterModel> data = (response.data as List)
          .map((e) => HealthCenterModel.fromJson(e as Map<String, dynamic>))
          .toList();

      return right(data);
    } on DioException catch (e) {
      return left(ApiError.fromDioError(e).getFailure());
    } catch (e) {
      return left(Failure(error: 'Unexpected error occurred: ${e.toString()}'));
    }
  }

  @override
  FutureEither<List<CrecheListResponseModel>> getCrecheList(
    Ref ref,
    int teaGardenId,
  ) async {
    try {
      final response =
          await ref.read(apiServiceProvider).getCrecheList(teaGardenId);

      final List<CrecheListResponseModel> data = (response.data as List)
          .map((e) =>
              CrecheListResponseModel.fromJson(e as Map<String, dynamic>))
          .toList();

      return right(data);
    } on DioException catch (e) {
      return left(ApiError.fromDioError(e).getFailure());
    } catch (e) {
      return left(Failure(error: 'Unexpected error occurred: ${e.toString()}'));
    }
  }
}
