import 'package:clean_practice/base_architecture/core/master_object.dart';
import 'package:equatable/equatable.dart';

// ignore: must_be_immutable
class Product extends MasterObject<Product> {
  String? title;
  double? price;
  String? description;
  String? category;
  String? image;
  Rating? rating;

  Product({
    int? id,
    this.title,
    this.price,
    this.description,
    this.category,
    this.image,
    this.rating,
  }):super(id: id??0);

  @override
  List<Object?> get props =>
      [id, title, price, description, category, image, rating];

  @override
  Product fromMap(dynamicData) {
    return Product(
      id: dynamicData['id'] as int,
      title: dynamicData['title'] as String,
      price: (dynamicData['price'] as num).toDouble(),
      description: dynamicData['description'] as String,
      category: dynamicData['category'] as String,
      image: dynamicData['image'] as String,
      rating: dynamicData['rating'] != null
          ? Rating.fromJson(dynamicData['rating'] as Map<String, dynamic>)
          : null,
    );
  }

  @override
  List<Product> fromMapList(List dynamicDataList) {
    throw UnimplementedError();
  }

  @override
  Map<String, dynamic>? toMap(Product object) {
    return {
      'id': id,
      'title': title,
      'price': price,
      'description': description,
      'category': category,
      'image': image,
      'rating': rating?.toJson(),
    };
  }

  @override
  List<Map<String, dynamic>?> toMapList(List<MasterObject> objectList) {
    throw UnimplementedError();
  }

  
}

// ignore: must_be_immutable
class Rating extends Equatable {
  double? rate;
  int? count;

   Rating({
    this.rate,
    this.count,
  });

  factory Rating.fromJson(Map<String, dynamic> json) {
    return Rating(
      rate: (json['rate'] as num).toDouble(),
      count: json['count'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'rate': rate,
      'count': count,
    };
  }

  @override
  List<Object?> get props => [rate, count];
}
