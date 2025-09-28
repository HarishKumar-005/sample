import 'package:hive/hive.dart';

part 'course.g.dart';

@HiveType(typeId: 1)
class Course extends HiveObject {
  @HiveField(0)
  String title;

  Course({required this.title});
}

