import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/student.dart';
import '../repositories/student_repository.dart';
import '../repositories/session_repository.dart';
import 'attendance_screen.dart';
import 'summary_screen.dart';

class CourseDetailScreen extends StatelessWidget {
  final int courseKey;
  const CourseDetailScreen({super.key, required this.courseKey});

  @override
  Widget build(BuildContext context) {
    final studentsBox = Hive.box<Student>('students');
    final studentRepo = StudentRepository();
    final sessionRepo = SessionRepository();
    return Scaffold(
      appBar: AppBar(title: const Text('Course')),
      body: ValueListenableBuilder(
        valueListenable: studentsBox.listenable(),
        builder: (context, Box<Student> box, _) {
          final students = studentRepo.getStudentsByCourse(courseKey);
          return ListView.separated(
            itemCount: students.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final student = students[index];
              return ListTile(
                title: Text(student.name),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    await student.delete();
                  },
                ),
              );
            },
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () async {
                    final name = await _promptText(context, 'New student');
                    if (name != null && name.trim().isNotEmpty) {
                      await studentRepo.addStudent(name: name.trim(), courseKey: courseKey);
                    }
                  },
                  icon: const Icon(Icons.person_add_alt),
                  label: const Text('Add student'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () async {
                    final sessionKey = await sessionRepo.createSessionIfNotExists(
                      courseKey: courseKey,
                      date: DateTime.now(),
                    );
                    if (!context.mounted) return;
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => AttendanceScreen(courseKey: courseKey, sessionKey: sessionKey),
                      ),
                    );
                  },
                  icon: const Icon(Icons.checklist),
                  label: const Text("Today's attendance"),
                ),
              ),
              const SizedBox(width: 12),
              IconButton(
                tooltip: 'Summary',
                icon: const Icon(Icons.bar_chart),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => SummaryScreen(courseKey: courseKey),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<String?> _promptText(BuildContext context, String title, {String initial = ''}) async {
    final controller = TextEditingController(text: initial);
    return showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(title),
          content: TextField(controller: controller, autofocus: true),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(context, controller.text), child: const Text('Save')),
          ],
        );
      },
    );
  }
}

