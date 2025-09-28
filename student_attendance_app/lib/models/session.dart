import 'package:hive/hive.dart';

part 'session.g.dart';

@HiveType(typeId: 2)
class Session extends HiveObject {
  @HiveField(0)
  int courseKey;

  @HiveField(1)
  DateTime date;

  Session({required this.courseKey, required this.date});
}

