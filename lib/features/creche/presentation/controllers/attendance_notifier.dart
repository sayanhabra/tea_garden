// lib/features/attendance/presentation/controllers/attendance_notifier.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tea_garden_project/features/creche/domain/models/student_model.dart';
import 'package:tea_garden_project/features/creche/domain/repositories/attendance_detection_service.dart';

final attendanceProvider =
    StateNotifierProvider<AttendanceNotifier, AttendanceState>((ref) {
  return AttendanceNotifier();
});

class AttendanceState {
  final bool isCapturing;
  final bool isDetecting;
  final File? capturedImage;
  final List<StudentModel> students;
  final String? errorMessage;
  final AttendanceSession? currentSession;

  const AttendanceState({
    this.isCapturing = false,
    this.isDetecting = false,
    this.capturedImage,
    this.students = const [],
    this.errorMessage,
    this.currentSession,
  });

  AttendanceState copyWith({
    bool? isCapturing,
    bool? isDetecting,
    File? capturedImage,
    List<StudentModel>? students,
    String? errorMessage,
    AttendanceSession? currentSession,
  }) {
    return AttendanceState(
      isCapturing: isCapturing ?? this.isCapturing,
      isDetecting: isDetecting ?? this.isDetecting,
      capturedImage: capturedImage ?? this.capturedImage,
      students: students ?? this.students,
      errorMessage: errorMessage ?? this.errorMessage,
      currentSession: currentSession ?? this.currentSession,
    );
  }

  int get presentCount => students.where((s) => s.isPresent).length;
  int get absentCount => students.length - presentCount;
  int get totalCount => students.length;
}

class AttendanceNotifier extends StateNotifier<AttendanceState> {
  AttendanceNotifier() : super(const AttendanceState());

  Future<void> captureAndDetect() async {
    state = state.copyWith(isCapturing: true, errorMessage: null);

    try {
      // Open camera and capture image
      final image = await _pickImage();

      if (image == null) {
        state = state.copyWith(
          isCapturing: false,
          errorMessage: 'No image captured',
        );
        return;
      }

      state = state.copyWith(
        isCapturing: false,
        capturedImage: image,
        isDetecting: true,
      );

      // Detect students from image
      final detectedStudents =
          await AttendanceDetectionService.detectStudentsFromImage(image);

      state = state.copyWith(
        isDetecting: false,
        students: detectedStudents,
        currentSession: AttendanceSession(
          date: DateTime.now(),
          students: detectedStudents,
        ),
      );
    } catch (e) {
      state = state.copyWith(
        isCapturing: false,
        isDetecting: false,
        errorMessage: 'Failed to detect students: $e',
      );
    }
  }

  Future<void> recapture() async {
    state = const AttendanceState();
    await captureAndDetect();
  }

  Future<File?> _pickImage() async {
    // For now, return a dummy file
    // In real implementation, use CameraService.pickImageFromCamera()
    await Future.delayed(const Duration(milliseconds: 500));
    return null; // Placeholder
  }

  void toggleStudentAttendance(int studentId) {
    final updatedStudents = state.students.map((student) {
      if (student.id == studentId) {
        return student.copyWith(
          isPresent: !student.isPresent,
          detectedTime: !student.isPresent ? DateTime.now() : null,
        );
      }
      return student;
    }).toList();

    state = state.copyWith(
      students: updatedStudents,
      currentSession: AttendanceSession(
        date: state.currentSession?.date ?? DateTime.now(),
        students: updatedStudents,
      ),
    );
  }

  void submitAttendance() {
    // Submit attendance to server
    debugPrint('Submitting attendance...');
    debugPrint('Present: ${state.presentCount}');
    debugPrint('Absent: ${state.absentCount}');
    debugPrint(
        'Students: ${state.students.map((s) => '${s.name}: ${s.isPresent}')}');

    // Show success message
    // Reset after submission
    resetAttendance();
  }

  void resetAttendance() {
    state = const AttendanceState();
  }
}
