import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tea_garden_project/features/auth/domain/models/creche_list_response_model.dart';
import 'package:tea_garden_project/features/auth/domain/models/health_center_model.dart';
import 'package:tea_garden_project/features/auth/domain/models/tea_garden_list_model.dart';
import 'package:tea_garden_project/features/auth/domain/repositories/auth_repository.dart';

// Tea gardens list provider
final teaGardensListProvider =
    FutureProvider.autoDispose<List<TeaGardenListModel>>((ref) async {
  final authRepository = ref.read(authRepositoryProvider);
  final result = await authRepository.getTeaGardens(ref);

  return result.fold(
    (failure) => throw Exception(failure.error),
    (data) => data,
  );
});

// Make family provider autoDispose as well
final healthCentersProvider =
    FutureProvider.autoDispose.family<List<HealthCenterModel>, int>(
  (ref, teaGardenId) async {
    if (teaGardenId <= 0) return [];

    final authRepository = ref.read(authRepositoryProvider);
    final result = await authRepository.getHealthCenters(ref, teaGardenId);

    return result.fold(
      (failure) => throw Exception(failure.error),
      (data) => data,
    );
  },
);

final crecheListProvider =
    FutureProvider.autoDispose.family<List<CrecheListResponseModel>, int>(
  (ref, teaGardenId) async {
    if (teaGardenId <= 0) return [];

    final authRepository = ref.read(authRepositoryProvider);
    final result = await authRepository.getCrecheList(ref, teaGardenId);

    return result.fold(
      (failure) => throw Exception(failure.error),
      (data) => data,
    );
  },
);
