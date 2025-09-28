import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/student.dart';
import '../repositories/student_repository.dart';
import '../repositories/attendance_repository.dart';

class AttendanceScreen extends StatefulWidget {
  final int courseKey;
  final int sessionKey;
  const AttendanceScreen({super.key, required this.courseKey, required this.sessionKey});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  final StudentRepository _studentRepo = StudentRepository();
  final AttendanceRepository _attendanceRepo = AttendanceRepository();

  late Map<int, bool> _state;

  @override
  void initState() {
    super.initState();
    _state = _attendanceRepo.getAttendanceForSession(widget.sessionKey);
  }

  @override
  Widget build(BuildContext context) {
    final studentsBox = Hive.box<Student>('students');
    return Scaffold(
      appBar: AppBar(title: const Text('Mark Attendance')),
      body: ValueListenableBuilder(
        valueListenable: studentsBox.listenable(),
        builder: (context, Box<Student> box, _) {
          final students = _studentRepo.getStudentsByCourse(widget.courseKey);
          if (students.isEmpty) {
            return const Center(child: Text('No students in this course'));
          }
          return ListView.separated(
            itemCount: students.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final student = students[index];
              final studentKey = student.key as int;
              final present = _state[studentKey] ?? false;
              return SwitchListTile(
                title: Text(student.name),
                value: present,
                onChanged: (value) async {
                  final studentKey = student.key as int;
                  setState(() {
                    _state[studentKey] = value;
                  });
                  await _attendanceRepo.setAttendance(
                    studentKey: studentKey,
                    sessionKey: widget.sessionKey,
                    present: value,
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

