// lib/core/network/api_client.dart

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:tea_garden_project/core/network/api_endpoints.dart';
import 'package:tea_garden_project/core/network/auth_token_provider.dart';

final apiClientProvider = Provider<ApiClient>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: Endpoints.baseUrl,
      connectTimeout: const Duration(seconds: 35),
      sendTimeout: const Duration(seconds: 35),
      receiveTimeout: const Duration(seconds: 35),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  // Skip SSL verification for development
  (dio.httpClientAdapter as DefaultHttpClientAdapter).onHttpClientCreate =
      (client) {
        client.badCertificateCallback = (cert, host, port) => true;
        return client;
      };

  // Add interceptors
  dio.interceptors.addAll([
    PrettyDioLogger(
      requestBody: true,
      requestHeader: true,
      responseBody: true,
      compact: false,
    ),
    AuthInterceptor(ref),
    ErrorInterceptor(),
  ]);

  return ApiClient(dio: dio, ref: ref);
});

// Auth Interceptor
class AuthInterceptor extends Interceptor {
  final Ref ref;
  AuthInterceptor(this.ref);

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await ref.read(authTokenProvider.notifier).getToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }
}

// Error Interceptor
class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // Handle specific error codes
    switch (err.response?.statusCode) {
      case 401:
        // Unauthorized - clear token and redirect to login
        break;
      case 404:
        // Not found
        break;
      case 500:
        // Server error
        break;
    }
    handler.next(err);
  }
}

class ApiClient {
  final Dio _dio;
  final Ref ref;

  ApiClient({required Dio dio, required this.ref}) : _dio = dio;

  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onReceiveProgress,
  }) async {
    return await _dio.get(
      path,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
      onReceiveProgress: onReceiveProgress,
    );
  }

  Future<Response> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    return await _dio.post(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );
  }

  Future<Response> put(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    return await _dio.put(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );
  }

  Future<Response> patch(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    return await _dio.patch(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );
  }

  Future<Response> delete(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    return await _dio.delete(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    );
  }

  Future<Response> download(
    String url,
    String savePath, {
    ProgressCallback? onReceiveProgress,
  }) async {
    return await _dio.download(
      url,
      savePath,
      onReceiveProgress: onReceiveProgress,
    );
  }
}

// import 'package:connectivity_plus/connectivity_plus.dart';
// import 'dart:io';

// import 'package:dio/dio.dart';
// import 'package:dio/io.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';

// import 'package:path_provider/path_provider.dart';
// import 'package:pretty_dio_logger/pretty_dio_logger.dart';
// import 'package:tea_garden_project/core/network/auth_token_provider.dart';
// import 'package:tea_garden_project/core/shared/widgets/toast.dart';

// // part 'api_client.g.dart';

// final apiClientProvider = Provider<ApiClient>((ref) {
//   final dio = Dio();

//   // Skip SSL verification for dev environments
//   (dio.httpClientAdapter as DefaultHttpClientAdapter).onHttpClientCreate =
//       (client) {
//         client.badCertificateCallback =
//             (X509Certificate cert, String host, int port) => true;
//         return client;
//       };

//   dio.options
//     ..baseUrl = Endpoints.baseUrl
//     ..connectTimeout = const Duration(seconds: 35)
//     ..sendTimeout = const Duration(seconds: 35)
//     ..receiveTimeout = const Duration(seconds: 35);

//   dio.interceptors.add(
//     PrettyDioLogger(requestBody: true, requestHeader: true, responseBody: true),
//   );

//   return ApiClient(ref: ref, dio: dio);
// });

// class ApiClient {
//   final Dio _dio;
//   final Ref ref;
//   ApiClient({required this.ref, required Dio dio}) : _dio = dio;
//   // API METHODS:

//   // Get:-----------------------------------------------------------------------
//   Future<Response> get(
//     String url, {
//     Map<String, dynamic>? queryParameters,
//     Object? data,
//     Options? options,
//     CancelToken? cancelToken,
//     ProgressCallback? onReceiveProgress,
//   }) async {
//     try {
//       _dio.options.headers.addAll({
//         'Authorization': await ref.read(authTokenProvider.notifier).getToken(),
//       });
//       Response response = await _dio.get(
//         url,
//         data: data,
//         queryParameters: queryParameters,
//         options: options,
//         cancelToken: cancelToken,
//         onReceiveProgress: onReceiveProgress,
//       );

//       return response;
//     } catch (e) {
//       rethrow;
//     }
//   }

//   // Post:----------------------------------------------------------------------
//   Future<Response> post(
//     String url, {
//     Object? data,
//     Map<String, dynamic>? queryParameters,
//     Options? options,
//     CancelToken? cancelToken,
//     ProgressCallback? onSendProgress,
//     ProgressCallback? onReceiveProgress,
//   }) async {
//     try {
//       _dio.options.headers.addAll({
//         'Authorization': await ref.read(authTokenProvider.notifier).getToken(),
//       });
//       final Response response = await _dio.post(
//         url,
//         data: data,
//         queryParameters: queryParameters,
//         options: options,
//         cancelToken: cancelToken,
//         onSendProgress: onSendProgress,
//         onReceiveProgress: onReceiveProgress,
//       );

//       return response;
//     } catch (e) {
//       rethrow;
//     }
//   }

//   // Post:----------------------------------------------------------------------
//   Future<Response> patch(
//     String url, {
//     Object? data,
//     Map<String, dynamic>? queryParameters,
//     Options? options,
//     CancelToken? cancelToken,
//     ProgressCallback? onSendProgress,
//     ProgressCallback? onReceiveProgress,
//   }) async {
//     try {
//       final token = await ref.read(authTokenProvider.notifier).getToken();
//       print(token);
//       _dio.options.headers.addAll({
//         'Authorization': await ref.read(authTokenProvider.notifier).getToken(),
//       });
//       final Response response = await _dio.patch(
//         url,
//         data: data,
//         queryParameters: queryParameters,
//         options: options,
//         cancelToken: cancelToken,
//         onSendProgress: onSendProgress,
//         onReceiveProgress: onReceiveProgress,
//       );
//       return response;
//     } catch (e) {
//       rethrow;
//     }
//   }

//   // Put:----------------------------------------------------------------------
//   Future<Response> put(
//     String url, {
//     Object? data,
//     Map<String, dynamic>? queryParameters,
//     Options? options,
//     CancelToken? cancelToken,
//     ProgressCallback? onSendProgress,
//     ProgressCallback? onReceiveProgress,
//   }) async {
//     try {
//       // final token = await ref.read(authTokenProvider.notifier).getToken();
//       // print(token);
//       _dio.options.headers.addAll({
//         'Authorization': await ref.read(authTokenProvider.notifier).getToken(),
//       });
//       final Response response = await _dio.put(
//         url,
//         data: data,
//         queryParameters: queryParameters,
//         options: options,
//         cancelToken: cancelToken,
//         onSendProgress: onSendProgress,
//         onReceiveProgress: onReceiveProgress,
//       );
//       return response;
//     } catch (e) {
//       rethrow;
//     }
//   }

//   //Download:-----------------------------------------------------------------------
//   // Future<Response?> download(String url) async {
//   //   try {
//   //     _dio.options.headers.addAll({
//   //       'Authorization':
//   //           'Bearer ${await ref.read(authTokenProvider.notifier).getToken()}'
//   //     });
//   //     Directory? appDocumentsDir = await getExternalStorageDirectory();
//   //     if (appDocumentsDir == null) return null;
//   //     Response response =
//   //         await _dio.download(url, path.join(appDocumentsDir.path, 'tasar'));
//   //     return response;
//   //   } catch (e) {
//   //     rethrow;
//   //   }
//   // }
//   Future<Response<dynamic>> download(String url) async {
//     try {
//       var appDirectory = await getApplicationDocumentsDirectory();
//       // Directory? appDirectory = await getExternalStorageDirectory();

//       var res = await _dio.download(
//         url,
//         '${appDirectory.path}/${url.split('/').last}',
//         // '/storage/emulated/0/Download/${url.split('/').last}',
//         onReceiveProgress: (count, total) {
//           String progressValue =
//               'Downloading: ${((count / total) * 100).toStringAsFixed(0)}%';
//           if (count == total) {
//             progressValue = 'Downloading Completed';
//             successToast(
//               'Downloaded Successfully',
//               'storage/emulated/0/Download',
//               duration: const Duration(seconds: 15),
//               // '${appDirectory?.path}/${url.split('/').last}',
//               // duration: const Duration(seconds: 15)
//             );
//             debugPrint(
//               'download path: ${appDirectory.path}/${url.split('/').last}',
//             );
//           }
//           debugPrint("Download Progress Value: $progressValue");
//         },
//       );
//       // print('response is ${res.data}');
//       return res;
//     } catch (e) {
//       rethrow;
//     }
//   }
// }

// class Endpoints {
//   // Base URL

//   static const String baseUrl = 'http://192.168.0.165:8000/';

//   final int? connectionTimeout = 300 * 1000;
//   final int? responseTimeout = 300 * 1000;

//   // GET Endpoints

//   static const String teaGardenList = '${baseUrl}reports/teagardenlist/';
// }
