// lib/features/attendance/data/services/attendance_detection_service.dart

import 'dart:io';
import 'package:tea_garden_project/features/creche/domain/models/student_model.dart';

class AttendanceDetectionService {
  // Dummy student database
  static final List<StudentModel> _dummyStudents = [
    const StudentModel(
        id: 1,
        name: "John Doe",
        rollNumber: "2024001",
        className: "10th Grade"),
    const StudentModel(
        id: 2,
        name: "Jane Smith",
        rollNumber: "2024002",
        className: "10th Grade"),
    const StudentModel(
        id: 3,
        name: "Mike Johnson",
        rollNumber: "2024003",
        className: "10th Grade"),
    const StudentModel(
        id: 4,
        name: "Sarah Williams",
        rollNumber: "2024004",
        className: "10th Grade"),
    const StudentModel(
        id: 5,
        name: "David Brown",
        rollNumber: "2024005",
        className: "10th Grade"),
    const StudentModel(
        id: 6,
        name: "Emily Davis",
        rollNumber: "2024006",
        className: "10th Grade"),
  ];

  // Simulate API call for face detection
  static Future<List<StudentModel>> detectStudentsFromImage(File image) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 2));

    // Simulate detection - randomly select 3-5 students
    final random =
        DateTime.now().millisecondsSinceEpoch % _dummyStudents.length;
    final detectedCount = 3 + (random % 3); // 3 to 5 students

    final detectedStudents = _dummyStudents.take(detectedCount).map((student) {
      return student.copyWith(
        isPresent: true,
        detectedTime: DateTime.now(),
      );
    }).toList();

    // Add some absent students
    final absentStudents = _dummyStudents.skip(detectedCount).map((student) {
      return student.copyWith(isPresent: false);
    }).toList();

    return [...detectedStudents, ...absentStudents];
  }

  // Simulate API call for single student detection
  static Future<StudentModel?> detectSingleStudent(File image) async {
    await Future.delayed(const Duration(seconds: 1));

    // Simulate detection - return a random student
    final random =
        DateTime.now().millisecondsSinceEpoch % _dummyStudents.length;
    return _dummyStudents[random].copyWith(
      isPresent: true,
      detectedTime: DateTime.now(),
    );
  }
}
