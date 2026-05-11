// lib/features/creche/domain/repositories/auth_repository.dart

import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tea_garden_project/core/network/error_handler.dart';
import 'package:tea_garden_project/core/shared/widgets/failure.dart';
import 'package:tea_garden_project/core/network/api_service.dart';
import 'package:dio/dio.dart';
import 'package:tea_garden_project/features/creche/domain/models/creche_login_request_model.dart';
import 'package:tea_garden_project/features/creche/domain/models/creche_login_response_model.dart';

// abstract class CrecheAuthRepository {
//   Future<Either<Failure, CrecheLoginResponseModel>> crecheLogin(
//       CrecheLoginRequestModel request);
//   Future<Either<Failure, Map<String, dynamic>>> refreshToken();
// }

// final crecheAuthRepositoryProvider = Provider<CrecheAuthRepository>((ref) {
//   return CrecheAuthRepositoryImpl(ref: ref);
// });

// class CrecheAuthRepositoryImpl implements CrecheAuthRepository {
//   final Ref ref;

//   CrecheAuthRepositoryImpl({required this.ref});

//   @override
//   Future<Either<Failure, CrecheLoginResponseModel>> crecheLogin(
//       CrecheLoginRequestModel request) async {
//     try {
//       final response = await ref.read(apiServiceProvider).login(request);

//       if (response.statusCode == 200 || response.statusCode == 201) {
//         final loginResponse = CrecheLoginResponseModel.fromJson(response.data);
//         return Right(loginResponse);
//       } else {
//         return Left(Failure(
//             error: 'Login failed with status code: ${response.statusCode}'));
//       }
//     } on DioException catch (e) {
//       return Left(ApiError.fromDioError(e).getFailure());
//     } catch (e) {
//       return Left(Failure(error: 'Unexpected error: ${e.toString()}'));
//     }
//   }

//   @override
//   Future<Either<Failure, Map<String, dynamic>>> refreshToken() async {
//     try {
//       final response = await ref.read(apiServiceProvider).refreshToken();

//       if (response.statusCode == 200) {
//         return Right(response.data as Map<String, dynamic>);
//       } else {
//         return Left(Failure(error: 'Token refresh failed'));
//       }
//     } on DioException catch (e) {
//       return Left(ApiError.fromDioError(e).getFailure());
//     } catch (e) {
//       return Left(Failure(error: 'Unexpected error: ${e.toString()}'));
//     }
//   }
// }

// lib/features/creche/domain/repositories/auth_repository.dart

abstract class CrecheAuthRepository {
  Future<Either<Failure, CrecheLoginResponseModel>> crecheLogin(
      CrecheLoginRequestModel request);
  Future<Either<Failure, Map<String, dynamic>>> refreshToken();
}

final crecheAuthRepositoryProvider = Provider<CrecheAuthRepository>((ref) {
  return CrecheAuthRepositoryImpl(ref: ref);
});

class CrecheAuthRepositoryImpl implements CrecheAuthRepository {
  final Ref ref;

  CrecheAuthRepositoryImpl({required this.ref});

  @override
  Future<Either<Failure, CrecheLoginResponseModel>> crecheLogin(
      CrecheLoginRequestModel request) async {
    try {
      final response = await ref.read(apiServiceProvider).login(request);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final loginResponse = CrecheLoginResponseModel.fromJson(response.data);
        return Right(loginResponse);
      } else {
        return Left(Failure(
            error: 'Login failed with status code: ${response.statusCode}'));
      }
    } on DioException catch (e) {
      // Extract error message from response
      String errorMessage = _extractErrorMessage(e);
      return Left(Failure(error: errorMessage));
    } catch (e) {
      return Left(Failure(error: 'Unexpected error: ${e.toString()}'));
    }
  }

  String _extractErrorMessage(DioException e) {
    // Handle bad response (400, 401, 403, etc.)
    if (e.type == DioExceptionType.badResponse) {
      final responseData = e.response?.data;

      if (responseData != null) {
        // Check for non_field_errors (your API response format)
        if (responseData is Map &&
            responseData.containsKey('non_field_errors')) {
          final errors = responseData['non_field_errors'];
          if (errors is List && errors.isNotEmpty) {
            return errors.first.toString();
          }
        }

        // Check for other common error formats
        if (responseData is Map) {
          // Check for message field
          if (responseData.containsKey('message')) {
            return responseData['message'].toString();
          }
          // Check for error field
          if (responseData.containsKey('error')) {
            return responseData['error'].toString();
          }
          // Check for detail field (Django REST framework)
          if (responseData.containsKey('detail')) {
            return responseData['detail'].toString();
          }
          // Check for username errors
          if (responseData.containsKey('username')) {
            final usernameErrors = responseData['username'];
            if (usernameErrors is List && usernameErrors.isNotEmpty) {
              return usernameErrors.first.toString();
            }
          }
          // Check for password errors
          if (responseData.containsKey('password')) {
            final passwordErrors = responseData['password'];
            if (passwordErrors is List && passwordErrors.isNotEmpty) {
              return passwordErrors.first.toString();
            }
          }
        }

        // Return status message if available
        if (e.response?.statusMessage != null) {
          return e.response!.statusMessage!;
        }
      }

      return 'Invalid credentials. Please try again.';
    }

    // Handle other Dio errors
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return 'Connection timeout. Please try again.';
      case DioExceptionType.sendTimeout:
        return 'Send timeout. Please try again.';
      case DioExceptionType.receiveTimeout:
        return 'Receive timeout. Please try again.';
      case DioExceptionType.cancel:
        return 'Request was cancelled.';
      case DioExceptionType.connectionError:
        return 'No internet connection. Please check your network.';
      default:
        return 'Network error. Please check your connection.';
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> refreshToken() async {
    try {
      final response = await ref.read(apiServiceProvider).refreshToken();

      if (response.statusCode == 200) {
        return Right(response.data as Map<String, dynamic>);
      } else {
        return Left(Failure(error: 'Token refresh failed'));
      }
    } on DioException catch (e) {
      return Left(ApiError.fromDioError(e).getFailure());
    } catch (e) {
      return Left(Failure(error: 'Unexpected error: ${e.toString()}'));
    }
  }
}
