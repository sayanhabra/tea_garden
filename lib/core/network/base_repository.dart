// lib/core/network/base_repository.dart

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:tea_garden_project/core/network/error_handler.dart';
import 'package:tea_garden_project/core/shared/widgets/failure.dart';

typedef FutureEither<T> = Future<Either<Failure, T>>;

abstract class BaseRepository {
  @protected
  Future<Either<Failure, T>> safeApiCall<T>(
    Future<Response> Function() apiCall, {
    T Function(dynamic data)? customParser,
    bool showErrorToast = true,
  }) async {
    try {
      final response = await apiCall();

      if (response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300) {
        if (customParser != null) {
          return Right(customParser(response.data));
        }

        // Handle different return types
        if (T == Response) {
          return Right(response as T);
        }

        return Right(_defaultParser<T>(response.data));
      }

      // Handle non-success status codes
      final apiError = ApiError.custom(
        error: 'Server Error',
        message: 'Status code: ${response.statusCode}',
      );
      return Left(apiError.getFailure());
    } on DioException catch (e) {
      final apiError = ApiError.fromDioError(e);
      return Left(apiError.getFailure());
    } catch (e) {
      final apiError = ApiError.fromError(e);
      return Left(apiError.getFailure());
    }
  }

  T _defaultParser<T>(dynamic data) {
    if (T == dynamic) return data as T;
    if (T == String) return data.toString() as T;
    if (T == Map<String, dynamic>) return data as T;
    if (T == List<dynamic>) return data as T;
    return data as T;
  }
}

// Extension for better handling
extension EitherExtension<T> on Either<Failure, T> {
  T getOrThrow() {
    return fold((failure) => throw failure, (value) => value);
  }

  T? getOrNull() {
    return fold((failure) => null, (value) => value);
  }

  Future<T> getOrCrash() async {
    return fold((failure) => throw Exception(failure.error), (value) => value);
  }
}
