import 'package:flutter/material.dart';

class SelectionProvider extends ChangeNotifier {
  int? _selectedCourseKey;
  int? _selectedSessionKey;

  int? get selectedCourseKey => _selectedCourseKey;
  int? get selectedSessionKey => _selectedSessionKey;

  void selectCourse(int? courseKey) {
    _selectedCourseKey = courseKey;
    notifyListeners();
  }

  void selectSession(int? sessionKey) {
    _selectedSessionKey = sessionKey;
    notifyListeners();
  }
}

