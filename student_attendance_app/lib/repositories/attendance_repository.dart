import 'package:hive/hive.dart';
import '../models/attendance.dart';

class AttendanceRepository {
  AttendanceRepository();

  Box<Attendance> get _box => Hive.box<Attendance>('attendance');

  /// Returns a map of studentKey -> present
  Map<int, bool> getAttendanceForSession(int sessionKey) {
    final records = _box.values.where((a) => a.sessionKey == sessionKey);
    final result = <int, bool>{};
    for (final r in records) {
      result[r.studentKey] = r.present;
    }
    return result;
  }

  Future<void> setAttendance({required int studentKey, required int sessionKey, required bool present}) async {
    for (final a in _box.values) {
      if (a.studentKey == studentKey && a.sessionKey == sessionKey) {
        a.present = present;
        await a.save();
        return;
      }
    }
    final record = Attendance(studentKey: studentKey, sessionKey: sessionKey, present: present);
    await _box.add(record);
  }

  int countPresentForStudentAcrossCourse({required int studentKey, required Iterable<int> sessionKeys}) {
    final keySet = sessionKeys.toSet();
    return _box.values
        .where((a) => a.studentKey == studentKey && keySet.contains(a.sessionKey) && a.present)
        .length;
  }
}

