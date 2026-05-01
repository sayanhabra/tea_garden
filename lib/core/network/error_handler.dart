// lib/core/network/api_error.dart

// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:tea_garden_project/core/network/auth_token_provider.dart';
import 'package:tea_garden_project/core/shared/widgets/failure.dart';
import 'package:tea_garden_project/core/shared/widgets/loader.dart';
import 'package:tea_garden_project/core/shared/widgets/toast.dart';

class NavigatorKey {
  static final rootNavigatorKey = GlobalKey<NavigatorState>();
  static final shellNavigatorKey = GlobalKey<NavigatorState>();
}

class ApiError implements Exception {
  late String? error;
  String? message;
  Failure failure = Failure(error: 'Something went wrong!');
  ProviderContainer? container;

  // Default constructor
  ApiError({
    this.error,
    this.message,
    Failure? failure,
    ProviderContainer? container,
  }) {
    this.failure =
        failure ??
        Failure(error: error ?? 'Something went wrong', message: message);
    this.container = container ?? ProviderContainer();
    if (error != null || message != null) {
      errorToast(
        error ?? 'Something went wrong',
        message ?? 'Please try again',
      );
    }
  }

  // Factory constructor for Dio errors
  factory ApiError.fromDioError(
    DioException dioError, {
    ProviderContainer? container,
  }) {
    final apiError = ApiError(container: container);
    apiError._handleDioError(dioError);
    return apiError;
  }

  // Factory constructor for general errors
  factory ApiError.fromError(dynamic error, {ProviderContainer? container}) {
    final apiError = ApiError(container: container);
    apiError.error = error.toString();
    apiError.message = 'An unexpected error occurred';
    apiError.failure = Failure(
      error: apiError.error,
      message: apiError.message,
    );
    errorToast(apiError.error ?? 'Error', apiError.message);
    return apiError;
  }

  // Factory constructor for custom errors
  factory ApiError.custom({
    required String error,
    String? message,
    ProviderContainer? container,
  }) {
    final apiError = ApiError(container: container);
    apiError.error = error;
    apiError.message = message ?? 'Please try again';
    apiError.failure = Failure(error: error, message: apiError.message);
    errorToast(error, apiError.message);
    return apiError;
  }

  void _handleDioError(DioException dioError) {
    try {
      if (dioError.response?.statusCode == 503) {
        this.failure = Failure(
          error: "Opps! We're under maintenance",
          message: 'Please try again later.',
        );
        this.error = this.failure.error;
        this.message = this.failure.message;
        errorToast(this.error ?? 'Error', this.message);
        return;
      }

      switch (dioError.type) {
        case DioExceptionType.cancel:
          this.error = 'Request to API server was cancelled';
          this.message = 'Please try again.';
          this.failure = Failure(error: this.error, message: this.message);
          break;

        case DioExceptionType.connectionTimeout:
          this.error = 'Connection timeout with API server';
          this.message = 'Please try again.';
          this.failure = Failure(error: this.error, message: this.message);
          break;

        case DioExceptionType.receiveTimeout:
          this.error = 'Receive timeout in connection with API server';
          this.message = 'Please try again.';
          this.failure = Failure(error: this.error, message: this.message);
          break;

        case DioExceptionType.sendTimeout:
          this.error = 'Send timeout in connection with API server';
          this.message = 'Please try again.';
          this.failure = Failure(error: this.error, message: this.message);
          break;

        case DioExceptionType.badResponse:
          debugPrint('Error Code: ${dioError.response?.statusCode}');
          this._handleBadResponse(dioError);
          break;

        case DioExceptionType.unknown:
          debugPrint('Error: ${dioError.error}');
          debugPrint('Error Message: ${dioError.message}');
          debugPrint('Error Response: ${dioError.response}');
          debugPrint('Error Type: ${dioError.type}');
          debugPrint('Error Stacktrace: ${dioError.stackTrace}');

          if (dioError.message?.contains('SocketException') ?? false) {
            this.error = 'No Internet Connection';
            this.message =
                'Please check your internet connection and try again.';
            this.failure = Failure(error: this.error, message: this.message);
          } else {
            this.error = 'Unexpected error occurred';
            this.message = 'Please try again later.';
            this.failure = Failure(error: this.error, message: this.message);
          }
          break;

        default:
          this.error = 'Something went wrong';
          this.message = 'Please try again.';
          this.failure = Failure(error: this.error, message: this.message);
          break;
      }

      // Show toast only if not showing already (except for unauthorized)
      if (dioError.response?.statusCode != 401 &&
          dioError.response?.statusCode != 403 &&
          dioError.response?.statusCode != 419) {
        errorToast(this.error ?? 'Error', this.message ?? 'Please try again');
      }

      stopLoading();
    } catch (e) {
      errorToast('Something went wrong!', 'Please try again');
      stopLoading();
    }
  }

  void _handleBadResponse(DioException dioError) {
    final statusCode = dioError.response?.statusCode;
    final responseData = dioError.response?.data;

    // Extract message from response
    String? responseMessage;
    if (responseData is Map) {
      responseMessage =
          responseData['error'] ??
          responseData['message'] ??
          responseData['msg'] ??
          responseData['detail'];
    }

    switch (statusCode) {
      case 400:
        this.error = 'Bad Request';
        this.message = responseMessage ?? 'Invalid request parameters.';
        break;
      case 401:
        this.error = 'Unauthorized';
        this.message = responseMessage ?? 'Please login again.';
        this._handleUnAuthorized(dioError);
        break;
      case 403:
        this.error = 'Forbidden';
        this.message = responseMessage ?? 'You do not have permission.';
        this._handleUnAuthorized(dioError);
        break;
      case 404:
        this.error = 'Not Found';
        this.message = responseMessage ?? 'Resource not found.';
        break;
      case 419:
        this.error = 'No Permission';
        this.message =
            responseMessage ?? 'You do not have permission for this action.';
        this._handleUnAuthorized(dioError);
        break;
      case 422:
        this.error = 'Validation Error';
        this.message = responseMessage ?? 'Please check your input.';
        break;
      case 429:
        this.error = 'Too Many Requests';
        this.message = 'Please wait before trying again.';
        break;
      case 500:
        this.error = 'Internal Server Error';
        this.message =
            'Something went wrong on our end. Please try again later.';
        break;
      case 502:
        this.error = 'Bad Gateway';
        this.message = 'Unable to reach the server. Please try again later.';
        break;
      case 503:
        this.error = 'Service Unavailable';
        this.message =
            'The service is temporarily unavailable. Please try again later.';
        break;
      default:
        this.error = 'Server Error';
        this.message = responseMessage ?? 'An unexpected error occurred.';
    }

    this.failure = Failure(error: this.error, message: this.message);
  }

  void _handleUnAuthorized(DioException dioError) async {
    errorToast('Session Expired', 'Please login again');

    // Clear auth token
    if (container != null) {
      await container!.read(authTokenProvider.notifier).clearToken();
    }

    // Navigate to login
    final context = NavigatorKey.rootNavigatorKey.currentContext;
    if (context != null) {
      context.go('/');
    }
  }

  Failure getFailure() => failure;

  static void commonErrorHandler(
    Failure l, {
    Function()? handler,
    bool showErrorToast = true,
  }) {
    if (showErrorToast) {
      errorToast(l.error ?? 'Something went wrong', l.message);
    }
    handler?.call();
    stopLoading();
  }

  @override
  String toString() => error ?? 'ApiError occurred';
}

// Extension for easier error handling
extension DioErrorExtension on DioException {
  ApiError toApiError({ProviderContainer? container}) {
    return ApiError.fromDioError(this, container: container);
  }
}

// Simplified error handler for Riverpod
class ApiErrorHandler {
  static T? handle<T>({
    required Object error,
    required StackTrace stackTrace,
    required T Function(Failure failure) onError,
    bool showToast = true,
  }) {
    if (error is ApiError) {
      if (showToast) {
        errorToast(error.error ?? 'Error', error.message);
      }
      return onError(error.getFailure());
    }

    if (error is DioException) {
      final apiError = ApiError.fromDioError(error);
      if (showToast) {
        errorToast(apiError.error ?? 'Error', apiError.message);
      }
      return onError(apiError.getFailure());
    }

    // Handle other errors
    final apiError = ApiError.fromError(error);
    if (showToast) {
      errorToast(apiError.error ?? 'Error', apiError.message);
    }
    return onError(apiError.getFailure());
  }
}
