import 'package:hive/hive.dart';
import '../models/course.dart';

class CourseRepository {
  CourseRepository();

  Box<Course> get _box => Hive.box<Course>('courses');

  List<Course> getAllCourses() {
    return _box.values.toList(growable: false);
  }

  Future<int> addCourse(String title) async {
    final course = Course(title: title);
    return _box.add(course);
  }

  Future<void> renameCourse(int key, String newTitle) async {
    final course = _box.get(key);
    if (course == null) return;
    course.title = newTitle;
    await course.save();
  }

  Future<void> deleteCourse(int key) async {
    await _box.delete(key);
  }
}

