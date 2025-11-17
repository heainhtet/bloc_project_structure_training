import 'package:clean_practice/base_architecture/domain/entity/rating_entity.dart';
import 'package:clean_practice/base_architecture/domain/model/product_model.dart';
import 'package:clean_practice/base_architecture/core/base_entity.dart';
import 'package:hive_flutter/hive_flutter.dart';
part 'product_entity.g.dart';

@HiveType(typeId: 1)
class ProductEntity extends BaseEntity<Product, ProductEntity>
    with HiveObjectMixin {
  @HiveField(0)
  int id;

  @HiveField(1)
  String? title;

  @HiveField(2)
  double? price;

  @HiveField(3)
  String? description;

  @HiveField(4)
  String? category;

  @HiveField(5)
  String? image;

  @HiveField(7)
  RatingEntity? ratingEntity;

  ProductEntity({
    required this.id,
    this.title,
    this.price,
    this.description,
    this.category,
    this.image,
    this.ratingEntity,
  });

  @override
  Product toModel() {
    return Product(
      id: id,
      title: title,
      price: price,
      description: description,
      category: category,
      image: image,
      rating: ratingEntity != null
          ? Rating(rate: ratingEntity?.rate, count: ratingEntity?.count)
          : null,
    );
  }

  @override
  ProductEntity fromModel(Product model) {
    return ProductEntity(
      id: model.id,
      title: model.title,
      price: model.price,
      description: model.description,
      category: model.category,
      image: model.image,
      ratingEntity: ratingEntity,
    );
  }

  // static void register() {
  //   Hive.registerAdapter(ProductEntityAdapter());
  //   Hive.registerAdapter(RatingEntityAdapter());
  // }
}

