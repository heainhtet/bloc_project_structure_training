import 'package:clean_practice/base_architecture/core/master_object.dart';
import 'package:clean_practice/base_architecture/domain/usecase/baste_usecase.dart';
import 'package:clean_practice/base_architecture/presentation/bloc/api_event.dart';
import 'package:clean_practice/base_architecture/presentation/bloc/api_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BaseBloc<T extends MasterObject<T>> extends Bloc<ApiEvent, ApiState> {
  final CrudUseCase<T> crudUsecase;

  BaseBloc({required this.crudUsecase}) : super(const ApiInitial()) {
    on<FetchDataEvent<List<T>>>(_onFetchAllData);
    on<FetchDataEvent<T>>(_onFetchById);
    on<CreateDataEvent<T, T>>(_onCreate);
    on<UpdateDataEvent<T, T>>(_onUpdate);
    on<DeleteDataEvent>(_onDelete);
  }

  Future<void> _onFetchAllData(
      FetchDataEvent<List<T>> event, Emitter<ApiState> emit) async {
    emit(const ApiLoading());
    try {
      final response = await crudUsecase.get<List<T>>(
        endpoint: event.endpoint,
        parser: event.parser,
      );

      if (response.success && response.data != null) {
        emit(ApiSuccess<List<T>>(response.data!));
      } else {
        emit(ApiFailure(response.message ?? 'failed to fetch data',
            statusCode: response.statusCode));
      }
    } catch (e) {
      emit(ApiFailure('Unexpect error: $e'));
    }
  }

  Future<void> _onFetchById(
    FetchDataEvent<T> event,
    Emitter<ApiState> emit,
  ) async {
    emit(const ApiLoading());
    try {
      final response = await crudUsecase.getById(
        endpoint: event.endpoint,
        parser: event.parser,
      );

      if (response.success && response.data != null) {
        emit(ApiSuccess<T>(response.data!));
      } else {
        emit(ApiFailure(response.message ?? 'failed to fetch data',
            statusCode: response.statusCode));
      }
    } catch (e) {
      emit(ApiFailure('Unexpect error: $e'));
    }
  }

  Future<void> _onCreate(
    CreateDataEvent<T, T> event,
    Emitter<ApiState> emit,
  ) async {
    emit(const ApiLoading());
    try {
      final response = await crudUsecase.create(
        endpoint: event.endpoint,
        data: event.data,
        parser: event.parser,
      );

      if (response.success && response.data != null) {
        emit(ApiSuccess<T>(response.data!));
      } else {
        emit(ApiFailure(response.message ?? 'failed to fetch data',
            statusCode: response.statusCode));
      }
    } catch (e) {
      emit(ApiFailure('Unexpected error: $e'));
    }
  }

  Future<void> _onUpdate(
    UpdateDataEvent<T, T> event,
    Emitter<ApiState> emit,
  ) async {
    emit(const ApiLoading());
    try {
      final response = await crudUsecase.update(
        endpoint: event.endpoint,
        id: event.id,
        data: event.data,
        parser: event.parser,
      );

      if (response.success && response.data != null) {
        emit(ApiSuccess<T>(response.data!));
      }
    } catch (e) {
      emit(ApiFailure('Unexpected error: $e'));
    }
  }

  Future<void> _onDelete(
    DeleteDataEvent event,
    Emitter<ApiState> emit,
  ) async {
    emit(const ApiLoading());
    try {
      final response = await crudUsecase.delete(event.endpoint, event.id);
      if (response.success) {
        emit(ApiOperationSuccess('Delete ${event.id} successfully'));
      } else {
        emit(ApiFailure(response.message ?? 'Failed to delete by ${event.id}',
            statusCode: response.statusCode));
      }
    } catch (e) {
      emit(ApiFailure('Unexpected error: $e'));
    }
  }
}
