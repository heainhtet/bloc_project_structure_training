import 'package:equatable/equatable.dart';

abstract class ApiEvent extends Equatable {
  const ApiEvent();

  @override
  List<Object?> get props => [];
}

class FetchDataEvent<T> extends ApiEvent {
  final String endpoint;
  final Map<String, dynamic>? queryParams;
  final T Function(dynamic json) parser;
  final bool isList;

  const FetchDataEvent({
    required this.endpoint,
    this.queryParams,
    required this.parser,
    this.isList = false,
  });

  @override
  List<Object?> get props => [];
}

class CreateDataEvent<TRequest, TResponse> extends ApiEvent {
  final String endpoint;
  final TRequest data;
  final TResponse Function(dynamic json) parser;

  const CreateDataEvent({
    required this.endpoint,
    required this.data,
    required this.parser,
  });

  @override
  List<Object?> get props => [endpoint, data, parser];
}

class UpdateDataEvent<TRequest, TResponse> extends ApiEvent {
  final String endpoint;
  final int id;
  final TRequest data;
  final TResponse Function(dynamic json) parser;

  const UpdateDataEvent({
    required this.endpoint,
    required this.id,
    required this.data,
    required this.parser,
  });

  @override
  List<Object?> get props => [endpoint, id, data, parser];
}

class DeleteDataEvent extends ApiEvent {
  final String endpoint;
  final int id;

  const DeleteDataEvent({required this.endpoint, required this.id});

  @override
  List<Object?> get props => [endpoint, id];
}
