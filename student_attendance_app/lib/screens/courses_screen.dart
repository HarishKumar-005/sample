import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/course.dart';
import '../repositories/course_repository.dart';
import '../providers/selection_provider.dart';
import 'package:provider/provider.dart';
import 'course_detail_screen.dart';

class CoursesScreen extends StatelessWidget {
  const CoursesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = CourseRepository();
    final coursesBox = Hive.box<Course>('courses');
    return Scaffold(
      appBar: AppBar(title: const Text('Courses')),
      body: ValueListenableBuilder(
        valueListenable: coursesBox.listenable(),
        builder: (context, Box<Course> box, _) {
          final entries = box.toMap().entries.toList();
          if (entries.isEmpty) {
            return const Center(child: Text('No courses yet'));
          }
          return ListView.separated(
            itemCount: entries.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final entry = entries[index];
              final key = entry.key as int;
              final course = entry.value;
              return ListTile(
                title: Text(course.title),
                onTap: () {
                  context.read<SelectionProvider>().selectCourse(key);
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => CourseDetailScreen(courseKey: key),
                    ),
                  );
                },
                trailing: PopupMenuButton<String>(
                  onSelected: (value) async {
                    if (value == 'rename') {
                      final title = await _promptText(context, 'Rename course', initial: course.title);
                      if (title != null && title.trim().isNotEmpty) {
                        await repo.renameCourse(key, title.trim());
                      }
                    } else if (value == 'delete') {
                      await repo.deleteCourse(key);
                    }
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(value: 'rename', child: Text('Rename')),
                    PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final title = await _promptText(context, 'New course');
          if (title != null && title.trim().isNotEmpty) {
            await repo.addCourse(title.trim());
          }
        },
        child: const Icon(Icons.add),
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

