import 'package:hive/hive.dart';
import '../models/session.dart';

class SessionRepository {
  SessionRepository();

  Box<Session> get _box => Hive.box<Session>('sessions');

  List<Session> getSessionsByCourse(int courseKey) {
    final sessions = _box.values.where((s) => s.courseKey == courseKey).toList(growable: true);
    sessions.sort((a, b) => b.date.compareTo(a.date));
    return sessions;
  }

  Future<int> createSessionIfNotExists({required int courseKey, required DateTime date}) async {
    for (final s in _box.values) {
      if (s.courseKey == courseKey && _isSameDate(s.date, date)) {
        return s.key as int;
      }
    }
    final session = Session(courseKey: courseKey, date: DateTime(date.year, date.month, date.day));
    return _box.add(session);
  }

  bool _isSameDate(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}

