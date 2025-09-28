import 'package:hive/hive.dart';
import '../models/student.dart';

class StudentRepository {
  StudentRepository();

  Box<Student> get _box => Hive.box<Student>('students');

  List<Student> getStudentsByCourse(int courseKey) {
    return _box.values.where((s) => s.courseKey == courseKey).toList(growable: false);
  }

  Future<int> addStudent({required String name, required int courseKey}) async {
    final student = Student(name: name, courseKey: courseKey);
    return _box.add(student);
  }

  Future<void> renameStudent(int key, String newName) async {
    final student = _box.get(key);
    if (student == null) return;
    student.name = newName;
    await student.save();
  }

  Future<void> deleteStudent(int key) async {
    await _box.delete(key);
  }
}

