import 'package:hive/hive.dart';

part 'food_entry.g.dart';

@HiveType(typeId: 0)
class FoodEntry extends HiveObject {
  @HiveField(0)
  late String foodName;

  @HiveField(1)
  late double calories;

  @HiveField(2)
  late double protein;

  @HiveField(3)
  late double carbohydrates;

  @HiveField(4)
  late double fat;

  @HiveField(5)
  late double fiber;

  @HiveField(6)
  late String servingSize;

  @HiveField(7)
  late DateTime dateTime;

  FoodEntry({
    required this.foodName,
    required this.calories,
    required this.protein,
    required this.carbohydrates,
    required this.fat,
    required this.fiber,
    required this.servingSize,
    required this.dateTime,
  });
}