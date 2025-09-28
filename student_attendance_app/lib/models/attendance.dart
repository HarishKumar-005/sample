import 'package:hive/hive.dart';

part 'attendance.g.dart';

@HiveType(typeId: 3)
class Attendance extends HiveObject {
  @HiveField(0)
  int studentKey;

  @HiveField(1)
  int sessionKey;

  @HiveField(2)
  bool present;

  Attendance({required this.studentKey, required this.sessionKey, required this.present});
}

