import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'models/student.dart';
import 'models/course.dart';
import 'models/session.dart';
import 'models/attendance.dart';
import 'screens/courses_screen.dart';
import 'providers/selection_provider.dart';
import 'repositories/course_repository.dart';
import 'repositories/student_repository.dart';

class StudentAttendanceApp extends StatefulWidget {
  const StudentAttendanceApp({super.key});

  @override
  State<StudentAttendanceApp> createState() => _StudentAttendanceAppState();
}

class _StudentAttendanceAppState extends State<StudentAttendanceApp> {
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(StudentAdapter());
    Hive.registerAdapter(CourseAdapter());
    Hive.registerAdapter(SessionAdapter());
    Hive.registerAdapter(AttendanceAdapter());
    await Hive.openBox<Course>('courses');
    await Hive.openBox<Student>('students');
    await Hive.openBox<Session>('sessions');
    await Hive.openBox<Attendance>('attendance');
    await _seedIfEmpty();
    setState(() {
      _initialized = true;
    });
  }

  Future<void> _seedIfEmpty() async {
    final courses = Hive.box<Course>('courses');
    final students = Hive.box<Student>('students');
    if (courses.isEmpty) {
      final courseRepo = CourseRepository();
      final mathKey = await courseRepo.addCourse('Mathematics');
      final sciKey = await courseRepo.addCourse('Science');
      final studentRepo = StudentRepository();
      await studentRepo.addStudent(name: 'Alice', courseKey: mathKey);
      await studentRepo.addStudent(name: 'Bob', courseKey: mathKey);
      await studentRepo.addStudent(name: 'Charlie', courseKey: sciKey);
    } else if (students.isEmpty) {
      final firstCourseKey = courses.keys.first as int;
      final studentRepo = StudentRepository();
      await studentRepo.addStudent(name: 'Student A', courseKey: firstCourseKey);
      await studentRepo.addStudent(name: 'Student B', courseKey: firstCourseKey);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_initialized) {
      return const MaterialApp(
        home: Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
      );
    }
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<SelectionProvider>(create: _createSelectionProvider),
      ],
      child: const MaterialApp(
        home: _HomeRouter(),
      ),
    );
  }
}

class _HomeRouter extends StatelessWidget {
  const _HomeRouter();

  @override
  Widget build(BuildContext context) {
    return const CoursesScreen();
  }
}

SelectionProvider _createSelectionProvider(BuildContext context) {
  return SelectionProvider();
}

