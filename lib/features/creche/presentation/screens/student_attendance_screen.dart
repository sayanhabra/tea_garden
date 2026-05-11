// lib/features/attendance/presentation/screens/student_attendance_screen.dart

import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tea_garden_project/core/shared/helpers/app_colors.dart';
import 'package:tea_garden_project/core/shared/widgets/custom_button.dart';
import 'package:tea_garden_project/features/auth/widgets/custom_app_bar.dart';
import 'package:tea_garden_project/features/creche/presentation/controllers/attendance_notifier.dart';
import 'package:tea_garden_project/features/creche/widgets/attendance_stats_card.dart';
import 'package:tea_garden_project/features/creche/widgets/student_list_item.dart';

class StudentAttendanceScreen extends ConsumerStatefulWidget {
  const StudentAttendanceScreen({super.key});

  @override
  ConsumerState<StudentAttendanceScreen> createState() =>
      _StudentAttendanceScreenState();
}

class _StudentAttendanceScreenState
    extends ConsumerState<StudentAttendanceScreen> {
  final ImagePicker _picker = ImagePicker();
  File? _capturedImage;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) return;
    } catch (e) {
      debugPrint('Camera initialization error: $e');
    }
  }

  Future<void> _captureImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );

      if (image != null) {
        setState(() {
          _capturedImage = File(image.path);
        });
        await _detectStudents();
      }
    } catch (e) {
      _showErrorSnackBar('Failed to capture image: $e');
    }
  }

  Future<void> _pickFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (image != null) {
        setState(() {
          _capturedImage = File(image.path);
        });
        await _detectStudents();
      }
    } catch (e) {
      _showErrorSnackBar('Failed to pick image: $e');
    }
  }

  Future<void> _detectStudents() async {
    final notifier = ref.read(attendanceProvider.notifier);
    await notifier.captureAndDetect();
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final attendanceState = ref.watch(attendanceProvider);
    final attendanceNotifier = ref.read(attendanceProvider.notifier);

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: const CustomAppBar(
        title: 'Registration',
        titleColor: AppColors.white,
        gradient: GradientAppBarStyles.teaGardenGradient,
        showBackButton: true,
      ),
      body: Column(
        children: [
          // Camera/Image Capture Section
          _buildImageCaptureSection(attendanceState, attendanceNotifier),

          // Loading Indicator
          if (attendanceState.isDetecting)
            const Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text(
                      'Detecting students...',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),

          // Attendance Results
          if (!attendanceState.isDetecting &&
              attendanceState.students.isNotEmpty)
            Expanded(
              child: Column(
                children: [
                  // Stats Cards
                  AttendanceStatsCard(
                    totalStudents: attendanceState.totalCount,
                    presentCount: attendanceState.presentCount,
                    absentCount: attendanceState.absentCount,
                  ),
                  const SizedBox(height: 8),

                  // Student List
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: attendanceState.students.length,
                      itemBuilder: (context, index) {
                        final student = attendanceState.students[index];
                        return StudentListItem(
                          student: student,
                          onToggle: () => attendanceNotifier
                              .toggleStudentAttendance(student.id),
                        );
                      },
                    ),
                  ),

                  // Submit Button
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: CustomButton(
                      text: 'Submit Attendance',
                      onPressed: () {
                        attendanceNotifier.submitAttendance();
                        _showSuccessSnackBar(
                            'Attendance submitted successfully!');
                        setState(() {
                          _capturedImage = null;
                        });
                      },
                      backgroundColor: Colors.green[700],
                      textColor: Colors.white,
                      width: double.infinity,
                      height: 50,
                      borderRadius: 12,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      icon: const Icon(Icons.check_circle, size: 20),
                      iconPosition: IconPosition.left,
                    ),
                  ),
                ],
              ),
            ),

          // Empty State
          if (!attendanceState.isDetecting &&
              attendanceState.students.isEmpty &&
              !attendanceState.isCapturing)
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.camera_alt,
                      size: 80,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No attendance data',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Tap the camera icon to capture student photos',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildImageCaptureSection(
      AttendanceState state, AttendanceNotifier notifier) {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          if (_capturedImage != null || state.capturedImage != null)
            Stack(
              children: [
                ClipRRect(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(20)),
                  child: Image.file(
                    _capturedImage ?? state.capturedImage!,
                    height: 200,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.6),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.camera_alt, color: Colors.white),
                      onPressed: () {
                        setState(() {
                          _capturedImage = null;
                        });
                        notifier.resetAttendance();
                        _captureImage();
                      },
                      tooltip: 'Take new photo',
                    ),
                  ),
                ),
              ],
            )
          else
            Container(
              height: 150,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Colors.green[100]!, Colors.green[50]!],
                ),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.photo_camera,
                      size: 50,
                      color: Colors.green[700],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Capture Student Photo',
                      style: TextStyle(
                        color: Colors.green[700],
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Action Buttons
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: state.isDetecting ? null : _captureImage,
                    icon: Icon(Icons.camera_alt, color: Colors.green[700]),
                    label: Text(
                      'Camera',
                      style: TextStyle(color: Colors.green[700]),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      side: BorderSide(color: Colors.green[700]!),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: state.isDetecting ? null : _pickFromGallery,
                    icon: Icon(Icons.photo_library, color: Colors.green[700]),
                    label: Text(
                      'Gallery',
                      style: TextStyle(color: Colors.green[700]),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      side: BorderSide(color: Colors.green[700]!),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
