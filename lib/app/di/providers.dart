// import 'package:dio/dio.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:go_router/go_router.dart';
// import 'package:tea_garden_project/app/router/app_router.dart';
// import 'package:tea_garden_project/core/network/api_client.dart';
// import 'package:tea_garden_project/core/network/network_info.dart';
// import 'package:tea_garden_project/core/storage/local_storage.dart';

// final localStorageProvider = Provider<LocalStorage>((ref) {
//   return SharedPrefsLocalStorage();
// });

// final networkInfoProvider = Provider<NetworkInfo>((ref) {
//   return const DefaultNetworkInfo();
// });

// final dioProvider = Provider<Dio>((ref) {
//   final Dio dio = Dio();
//   dio.options = BaseOptions(
//     connectTimeout: const Duration(seconds: 15),
//     receiveTimeout: const Duration(seconds: 15),
//     sendTimeout: const Duration(seconds: 15),
//     headers: <String, String>{'Content-Type': 'application/json'},
//   );
//   return dio;
// });

// final apiClientProvider = Provider<ApiClient>((ref) {
//   final Dio dio = ref.watch(dioProvider);
//   return ApiClient(dio: dio, networkInfo: ref.watch(networkInfoProvider));
// });

// final appRouterProvider = Provider<GoRouter>((ref) {
//   return AppRouter.createRouter();
// });
