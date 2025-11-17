
import 'package:hive_flutter/hive_flutter.dart';
part 'rating_entity.g.dart';


@HiveType(typeId: 2)
class RatingEntity extends HiveObject {
  @HiveField(0)
  final double rate;

  @HiveField(1)
  final int count;

  RatingEntity({required this.rate, required this.count});

  factory RatingEntity.fromJson(Map<String, dynamic> json) => RatingEntity(
        rate: (json['rate'] as num).toDouble(),
        count: json['count'] as int,
      );

  Map<String, dynamic> toJson() => {
        'rate': rate,
        'count': count,
      };
}
