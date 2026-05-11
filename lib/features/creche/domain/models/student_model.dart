// lib/features/attendance/domain/models/student_model.dart

import 'package:equatable/equatable.dart';

class StudentModel extends Equatable {
  final int id;
  final String name;
  final String rollNumber;
  final String className;
  final bool isPresent;
  final String? imageUrl;
  final DateTime? detectedTime;

  const StudentModel({
    required this.id,
    required this.name,
    required this.rollNumber,
    required this.className,
    this.isPresent = false,
    this.imageUrl,
    this.detectedTime,
  });

  StudentModel copyWith({
    int? id,
    String? name,
    String? rollNumber,
    String? className,
    bool? isPresent,
    String? imageUrl,
    DateTime? detectedTime,
  }) {
    return StudentModel(
      id: id ?? this.id,
      name: name ?? this.name,
      rollNumber: rollNumber ?? this.rollNumber,
      className: className ?? this.className,
      isPresent: isPresent ?? this.isPresent,
      imageUrl: imageUrl ?? this.imageUrl,
      detectedTime: detectedTime ?? this.detectedTime,
    );
  }

  @override
  List<Object?> get props =>
      [id, name, rollNumber, className, isPresent, imageUrl, detectedTime];
}

class AttendanceSession {
  final DateTime date;
  final List<StudentModel> students;
  final int totalCount;
  final int presentCount;
  final int absentCount;

  AttendanceSession({
    required this.date,
    required this.students,
  })  : totalCount = students.length,
        presentCount = students.where((s) => s.isPresent).length,
        absentCount = students.where((s) => !s.isPresent).length;
}
