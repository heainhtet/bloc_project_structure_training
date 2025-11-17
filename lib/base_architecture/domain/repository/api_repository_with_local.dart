
import 'dart:developer';

import 'package:clean_practice/base_architecture/core/api_response.dart';
import 'package:clean_practice/base_architecture/core/base_entity.dart';
import 'package:clean_practice/base_architecture/core/empty_response.dart';
import 'package:clean_practice/base_architecture/core/master_object.dart';
import 'package:clean_practice/base_architecture/data/local_datasource/local_datasource.dart';
import 'package:clean_practice/base_architecture/domain/repository/api_repository.dart';

class ApiRepositoryWithLocalStorage<T extends MasterObject<T>,
    E extends BaseEntity<T, E>> extends ApiRepository<T> {
  final LocalDataSource<T, E> localDataSource;

  ApiRepositoryWithLocalStorage({
    required super.networkClient,
    required super.tokenManager,
    required this.localDataSource,
  });

  @override
  Future<ApiResponse<T>> get<T>(
    String endPoint,
    T Function(dynamic p1) parser, {
    Map<String, dynamic>? queryParams,
    bool isList = false,
  }) async {
    try {
      final apiResponse = await super
          .get(endPoint, parser, queryParams: queryParams, isList: isList);

      if (apiResponse.success && apiResponse.data != null) {
        if (isList) {
          try {
            localDataSource.clear();
            final dataList = apiResponse.data! as List;
            for (var data in dataList) {
              await localDataSource.save(data);
            }
          } catch (e) {
            print('Local save error: $e');
          }
        }
      } else {
        try {
          final cacheEntitys = await localDataSource.getAll();
          log(cacheEntitys.toString());
          if (cacheEntitys.isNotEmpty) {
            if (isList) {
              return ApiResponse(success: true, data: cacheEntitys as T);
            }
          }
        } catch (cacheError) {
          return ApiResponse(
              success: false,
              message:
                  'API failed and cache access failed. Error: $cacheError, Cache error: $cacheError');
        }
      }
      log("response is ${apiResponse.toString()}");

      return apiResponse;
    } catch (e) {
      log("response error is ${e.toString()}");

      try {
        final cacheEntitys = await localDataSource.getAll();
        log(cacheEntitys.toString());
        if (cacheEntitys.isNotEmpty) {
          if (isList) {
            return ApiResponse(success: true, data: cacheEntitys as T);
          }
        }
      } catch (cacheError) {
        return ApiResponse(
            success: false,
            message:
                'API failed and cache access failed. Error: $e, Cache error: $cacheError');
      }
      log("response error is ${e.toString()}");
    }

    return const ApiResponse(success: false, message: 'Fail to call');
  }

  @override
  Future<ApiResponse<TResponse>> post<TRequest, TResponse>(
    String endpoint,
    TRequest data,
    TResponse Function(dynamic p1) parser,
  ) async {
    final entity = data as T;
    await localDataSource.save(entity);
    return super.post(endpoint, data, parser);
  }

  @override
  Future<ApiResponse<TResponse>> put<TRequest, TResponse>(
    String endpoint,
    int id,
    TRequest data,
    TResponse Function(dynamic p1) parser,
  ) async {
    final entity = data as T;
    await localDataSource.save(entity);
    return super.put(endpoint, id, data, parser);
  }

  @override
  Future<ApiResponse<EmptyResponse>> delete(String endpoint, int id) async {
    await localDataSource.delete(id);
    return super.delete(endpoint, id);
  }
}
