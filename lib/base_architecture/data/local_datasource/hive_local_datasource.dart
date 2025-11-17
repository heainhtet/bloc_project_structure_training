import 'package:clean_practice/base_architecture/core/base_entity.dart';
import 'package:clean_practice/base_architecture/core/master_object.dart';
import 'package:clean_practice/base_architecture/data/local_datasource/local_datasource.dart';
import 'package:clean_practice/base_architecture/presentation/bloc/api_state.dart';
import 'package:hive_flutter/hive_flutter.dart';

//LocalDataSource
class HiveLocalDataSourceImpl<T extends MasterObject,
    E extends BaseEntity<T, E>> extends LocalDataSource<T, E> {
  final Future<Box<E>> _boxFuture;
  final E Function() entityFactory;

  HiveLocalDataSourceImpl({
    required String boxname,
    required this.entityFactory,
    required void Function() registerAdapterCallback,
  }) : _boxFuture = _openAndRegisterBox<E>(boxname, registerAdapterCallback);

  static Future<Box<E>> _openAndRegisterBox<E>(
    String boxName,
    void Function() registerAdapterCallback,
  ) async {
    registerAdapterCallback();
    return Hive.openBox<E>(boxName);
  }

  @override
  Future<void> clear() async {
    try {} catch (e) {
      throw ApiFailure('Failed to clear cache: $e');
    }
  }

  @override
  Future<void> delete(int id) async {
    try {
      final box = await _boxFuture;
      return box.delete(id);
    } catch (e) {
      throw ApiFailure('Failed to delete item from cache: $e');
    }
  }

  @override
  Future<List<T>> getAll() async {
    try {
      final box = await _boxFuture;
      return box.values.map((e) => e.toModel()).toList();
    } catch (e) {
      throw ApiFailure('Failed to get all items from cache: $e');
    }
  }

  @override
  Future<T?> getById(int id) async {
    try {
      final box = await _boxFuture;
      final entity = box.get(id);
      return entity?.toModel();
    } catch (e) {
      throw ApiFailure('Failed to get item by id from cache: $e');
    }
  }

  @override
  Future<void> save(T model) async {
    try {
      final box = await _boxFuture;
      final entity = entityFactory().fromModel(model);
      return box.put(model.id, entity);
    } catch (e) {
      throw ApiFailure('Failed to save item to cache: $e');
    }
  }
}


