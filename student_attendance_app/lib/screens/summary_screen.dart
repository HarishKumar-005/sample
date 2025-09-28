import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive/hive.dart';
import '../models/student.dart';
import '../models/session.dart';
import '../models/attendance.dart';

class SummaryScreen extends StatelessWidget {
  final int courseKey;
  const SummaryScreen({super.key, required this.courseKey});

  @override
  Widget build(BuildContext context) {
    final students = Hive.box<Student>('students')
        .values
        .where((s) => s.courseKey == courseKey)
        .toList(growable: false);
    final sessions = Hive.box<Session>('sessions')
        .values
        .where((s) => s.courseKey == courseKey)
        .toList(growable: false);
    final attendance = Hive.box<Attendance>('attendance').values.toList(growable: false);

    final sessionKeys = sessions.map((s) => s.key as int).toList(growable: false);

    final counts = <int, int>{};
    for (final s in students) {
      final studentKey = s.key as int;
      counts[studentKey] = 0;
    }
    for (final a in attendance) {
      if (a.present && sessionKeys.contains(a.sessionKey)) {
        counts[a.studentKey] = (counts[a.studentKey] ?? 0) + 1;
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Summary'),
        actions: [
          IconButton(
            icon: const Icon(Icons.copy),
            tooltip: 'Copy CSV',
            onPressed: () async {
              final csv = _buildCsv(students, sessions, attendance);
              await Clipboard.setData(ClipboardData(text: csv));
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('CSV copied to clipboard')));
            },
          )
        ],
      ),
      body: ListView.separated(
        itemCount: students.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final s = students[index];
          final total = sessions.length;
          final present = counts[s.key as int] ?? 0;
          return ListTile(
            title: Text(s.name),
            subtitle: Text('Present $present / $total'),
          );
        },
      ),
    );
  }

  String _buildCsv(List<Student> students, List<Session> sessions, List<Attendance> attendance) {
    final sessionKeyToIndex = <int, int>{};
    for (var i = 0; i < sessions.length; i++) {
      sessionKeyToIndex[sessions[i].key as int] = i;
    }
    final matrix = List.generate(students.length, (_) => List.filled(sessions.length, ''));
    for (final a in attendance) {
      if (a.present && sessionKeyToIndex.containsKey(a.sessionKey)) {
        final studentRow = students.indexWhere((s) => s.key == a.studentKey);
        final sessionCol = sessionKeyToIndex[a.sessionKey]!;
        if (studentRow >= 0) matrix[studentRow][sessionCol] = '1';
      }
    }
    final header = ['Student', ...sessions.map((s) => s.date.toIso8601String().split('T').first)];
    final rows = <List<String>>[header];
    for (var r = 0; r < students.length; r++) {
      rows.add([students[r].name, ...matrix[r]]);
    }
    return rows.map((r) => r.map(_escapeCsv).join(',')).join('\n');
  }

  String _escapeCsv(String value) {
    final needsQuotes = value.contains(',') || value.contains('"') || value.contains('\n');
    var v = value.replaceAll('"', '""');
    if (needsQuotes) v = '"$v"';
    return v;
  }
}