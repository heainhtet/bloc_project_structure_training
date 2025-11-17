import 'package:clean_practice/base_architecture/core/api_response.dart';
import 'package:clean_practice/base_architecture/core/master_object.dart';
import 'package:clean_practice/base_architecture/domain/repository/api_repository.dart';

 class CrudUseCase<T extends MasterObject<T>> {
  final ApiRepository<T> repository;

  CrudUseCase({required this.repository});

  Future<ApiResponse<T>> get<T>({
    required String endpoint,
    required T Function(dynamic) parser,
  }) {
    return repository.get(
      endpoint,
      parser,
      isList: true,
    );
  }

  Future<ApiResponse<T>> getById({
    required String endpoint,
    required T Function(dynamic) parser,
  }) {
    return repository.get<T>(
      endpoint,
      parser,
    );
  }

  Future<ApiResponse<T>> create({
    required String endpoint,
    required T data,
    required T Function(dynamic) parser,
  }) {
    return repository.post<T, T>(
      endpoint,
      data,
      parser,
    );
  }

  Future<ApiResponse<T>> update({
    required String endpoint,
    required int id,
    required T data,
    required T Function(dynamic) parser,
  }) {
    return repository.put<T, T>(
      endpoint,
      id,
      data,
      parser,
    );
  }

  Future<ApiResponse<void>> delete(String endpoint, int id) {
    return repository.delete(endpoint, id);
  }
}
