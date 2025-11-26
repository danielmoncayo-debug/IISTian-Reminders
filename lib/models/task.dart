import 'package:hive/hive.dart';

part 'task.g.dart';

@HiveType(typeId: 0)
class Task extends HiveObject {
  @HiveField(0)
  String title;

  @HiveField(1)
  String category;

  @HiveField(2)
  String recurrence; // None, Hourly, Daily, Weekly, Monthly

  @HiveField(3)
  DateTime scheduledDate;

  @HiveField(4)
  int urgency; // 1-4

  @HiveField(5)
  bool isDone;

  @HiveField(6)
int position; // for ordering

Task({
  required this.title,
  required this.category,
  this.recurrence = 'None',
  required this.scheduledDate,
  this.urgency = 1,
  this.isDone = false,
  this.position = 0,
});}