// lib/core/network/base_api_service.dart

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:tea_garden_project/core/network/api_client.dart';

class BaseApiService {
  final ApiClient _client;

  BaseApiService(this._client);

  @protected
  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return await _client.get(
      path,
      queryParameters: queryParameters,
      options: options,
    );
  }

  @protected
  Future<Response> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return await _client.post(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }

  @protected
  Future<Response> put(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return await _client.put(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }

  @protected
  Future<Response> patch(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return await _client.patch(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }

  @protected
  Future<Response> delete(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return await _client.delete(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }
}
