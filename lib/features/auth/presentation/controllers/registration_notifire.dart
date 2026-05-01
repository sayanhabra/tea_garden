// lib/features/auth/presentation/controllers/registration_notifier.dart

import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tea_garden_project/core/network/api_service.dart';
import 'package:tea_garden_project/core/shared/widgets/toast.dart';
import 'package:tea_garden_project/features/auth/domain/models/creche_list_response_model.dart';
import 'package:tea_garden_project/features/auth/domain/models/health_center_model.dart';
import 'package:tea_garden_project/features/auth/domain/models/register_response_model.dart';
import 'package:tea_garden_project/features/auth/domain/models/registration_form_model.dart';
import 'package:tea_garden_project/features/auth/domain/models/tea_garden_list_model.dart';
import 'package:tea_garden_project/features/auth/presentation/controllers/auth_providers.dart';

final profileProvider =
    StateNotifierProvider<ProfileNotifier, ProfileFormModel>((ref) {
  return ProfileNotifier(ref: ref);
});

class ProfileNotifier extends StateNotifier<ProfileFormModel> {
  final Ref ref;

  // Async values for tea gardens, health centers, and creches
  AsyncValue<List<TeaGardenListModel>>? _teaGardensAsync;
  AsyncValue<List<HealthCenterModel>>? _healthCentersAsync;
  AsyncValue<List<CrecheListResponseModel>>? _crechesAsync;

  // Getters for async values
  AsyncValue<List<TeaGardenListModel>> get teaGardensAsync =>
      _teaGardensAsync ?? const AsyncValue.loading();
  AsyncValue<List<HealthCenterModel>> get healthCentersAsync =>
      _healthCentersAsync ?? const AsyncValue.loading();
  AsyncValue<List<CrecheListResponseModel>> get crechesAsync =>
      _crechesAsync ?? const AsyncValue.loading();

  // Getters for data lists
  List<TeaGardenListModel> get teaGardens =>
      _teaGardensAsync?.valueOrNull ?? [];
  List<HealthCenterModel> get healthCenters =>
      _healthCentersAsync?.valueOrNull ?? [];
  List<CrecheListResponseModel> get creches => _crechesAsync?.valueOrNull ?? [];

  // Getters for loading states
  bool get isLoadingTeaGardens => _teaGardensAsync?.isLoading ?? true;
  bool get isLoadingHealthCenters => _healthCentersAsync?.isLoading ?? false;
  bool get isLoadingCreches => _crechesAsync?.isLoading ?? false;

  // Getters for error states
  String? get teaGardensError => _teaGardensAsync?.error?.toString();
  String? get healthCentersError => _healthCentersAsync?.error?.toString();
  String? get crechesError => _crechesAsync?.error?.toString();

  ProfileNotifier({required this.ref}) : super(const ProfileFormModel()) {
    // Initialize listeners
    _initializeListeners();
  }

  // Initialize all listeners
  void _initializeListeners() {
    _listenToTeaGardens();
    // Health centers and creches will be loaded when tea garden is selected
  }

  // Listen to tea gardens provider
  void _listenToTeaGardens() {
    ref.listen<AsyncValue<List<TeaGardenListModel>>>(
      teaGardensListProvider,
      (previous, next) {
        _teaGardensAsync = next;
        state = state.copyWith(showValidationErrors: false);
      },
    );
  }

  // Listen to health centers provider based on selected tea garden
  void _listenToHealthCenters(int teaGardenId) {
    final healthCentersProviderInstance = healthCentersProvider(teaGardenId);

    ref.listen<AsyncValue<List<HealthCenterModel>>>(
      healthCentersProviderInstance,
      (previous, next) {
        _healthCentersAsync = next;
        state = state.copyWith(showValidationErrors: false);
      },
    );
  }

  // Listen to creches provider based on selected tea garden
  void _listenToCreches(int teaGardenId) {
    final crecheListProviderInstance = crecheListProvider(teaGardenId);

    ref.listen<AsyncValue<List<CrecheListResponseModel>>>(
      crecheListProviderInstance,
      (previous, next) {
        _crechesAsync = next;
        state = state.copyWith(showValidationErrors: false);
      },
    );
  }

  // Refresh tea gardens
  Future<void> refreshTeaGardens() async {
    ref.invalidate(teaGardensListProvider);
  }

  // Refresh health centers
  Future<void> refreshHealthCenters(int teaGardenId) async {
    ref.invalidate(healthCentersProvider(teaGardenId));
  }

  // Refresh creches
  Future<void> refreshCreches(int teaGardenId) async {
    ref.invalidate(crecheListProvider(teaGardenId));
  }

  // Update username
  void updateUsername(String v) => state = state.copyWith(
        username: v,
        usernameTouched: true,
        showValidationErrors: false,
      );

  // Update password
  void updatePassword(String v) => state = state.copyWith(
        password: v,
        passwordTouched: true,
        showValidationErrors: false,
      );

  // Update nurse name
  void updateName(String v) => state = state.copyWith(
        nurseName: v,
        nurseNameTouched: true,
        showValidationErrors: false,
      );

  // Update mobile number
  void updateMobile(String v) => state = state.copyWith(
        mobileNo: v,
        mobileNoTouched: true,
        showValidationErrors: false,
      );

  // Update address
  void updateAddress(String v) => state = state.copyWith(
        address: v,
        addressTouched: true,
        showValidationErrors: false,
      );

  // Update role
  void updateRole(Role? role) => state = state.copyWith(
        role: role,
        roleTouched: true,
        showValidationErrors: false,
      );

  // Update health center
  void updateHealthCenter(String? id) {
    state = state.copyWith(
      healthCenterId: id,
      healthCenterTouched: true,
      showValidationErrors: false,
    );
  }

  // Update creche
  void updateCreche(String? id) {
    state = state.copyWith(
      crecheId: id,
      crecheTouched: true,
      showValidationErrors: false,
    );
  }

  // Update tea garden - this triggers loading of health centers and creches
  void updateTeaGarden(String? id) async {
    final previousTeaGardenId = state.teaGardenId;

    // Reset selections when tea garden changes
    state = state.copyWith(
      teaGardenId: id,
      teaGardenTouched: true,
      healthCenterId: null, // Reset health center
      crecheId: null, // Reset creche
      showValidationErrors: false,
    );

    // Load health centers and creches for the selected tea garden
    if (id != null && id.isNotEmpty && id != previousTeaGardenId) {
      final teaGardenIdInt = int.tryParse(id);
      if (teaGardenIdInt != null && teaGardenIdInt > 0) {
        // Listen to providers
        _listenToHealthCenters(teaGardenIdInt);
        _listenToCreches(teaGardenIdInt);

        // Trigger the providers by reading them
        ref.read(healthCentersProvider(teaGardenIdInt));
        ref.read(crecheListProvider(teaGardenIdInt));
      }
    } else if (id == null || id.isEmpty) {
      // Clear data if no tea garden selected
      _healthCentersAsync = const AsyncValue.data([]);
      _crechesAsync = const AsyncValue.data([]);
    }
  }

  // Update qualification
  void updateQualification(String v) => state = state.copyWith(
        qualification: v,
        qualificationTouched: true,
        showValidationErrors: false,
      );

  // lib/features/auth/presentation/controllers/registration_notifier.dart

  void updatePhotos(List<String> photos) {
    state = state.copyWith(
      photos: photos,
      showValidationErrors: false,
    );

    // Show immediate feedback if photos are added/removed
    if (state.showValidationErrors) {
      // Re-validate to show error immediately
      state = state.copyWith(showValidationErrors: true);
    }
  }

// Update pickImage method to use multi-image picker
  Future<void> pickImages(ImageSource source) async {
    final picker = ImagePicker();

    if (source == ImageSource.camera) {
      // For camera, pick single image and add to list
      final file = await picker.pickImage(source: source);
      if (file != null) {
        final bytes = await File(file.path).readAsBytes();
        final base64Image = base64Encode(bytes);
        final newPhotos = List<String>.from(state.photos)..add(base64Image);
        state = state.copyWith(photos: newPhotos, showValidationErrors: false);
      }
    } else {
      // For gallery, pick multiple images
      final List<XFile>? files = await picker.pickMultiImage();
      if (files != null && files.isNotEmpty) {
        final maxImages = _getMaxImagesForRole(state.role);
        final remainingSlots = maxImages - state.photos.length;
        final filesToAdd = files.take(remainingSlots).toList();

        final List<String> newPhotos = List<String>.from(state.photos);
        for (var file in filesToAdd) {
          final bytes = await File(file.path).readAsBytes();
          newPhotos.add(base64Encode(bytes));
        }
        state = state.copyWith(photos: newPhotos, showValidationErrors: false);
      }
    }
  }

// Remove a specific photo
  void removePhoto(int index) {
    final newPhotos = List<String>.from(state.photos)..removeAt(index);
    state = state.copyWith(photos: newPhotos);
  }

// Get max images based on role
  int _getMaxImagesForRole(Role? role) {
    switch (role) {
      case Role.head_nurse:
        return 1;
      case Role.nurse:
        return 1;
      case Role.doctor:
        return 1;
      case Role.attendant:
        return 1;
      case Role.super_attendant:
        return 1;
      default:
        return 1;
    }
  }

// Update submit method to include multiple photos
  // Future<void> submit() async {
  //   // Mark all fields as touched to show validation errors
  //   state = state.markAllTouched();

  //   if (!state.isValid) {
  //     debugPrint('Form validation failed');
  //     debugPrint('Role: ${state.role}');
  //     debugPrint('HealthCenterId: ${state.healthCenterId}');
  //     debugPrint('CrecheId: ${state.crecheId}');
  //     debugPrint('Photos count: ${state.photos.length}');
  //     debugPrint('Required photos: ${state.minPhotosRequired}');
  //     return;
  //   }

  //   // Set submitting state
  //   state = state.copyWith(isSubmitting: true, isSubmitted: true);

  //   try {
  //     // Prepare the data for API submission
  //     final data = {
  //       "username": state.username,
  //       "password": state.password,
  //       "nurse_name": state.nurseName,
  //       "mobile_no": state.mobileNo,
  //       "address": state.address,
  //       "role": state.role?.toString().split('.').last,
  //       "health_center_id": state.healthCenterId,
  //       "creche_id": state.crecheId,
  //       "tea_garden_id": state.teaGardenId,
  //       "qualification": state.qualification,
  //       "photos": state.photos, // Send all photos
  //     };

  //     debugPrint("Submitting registration form...");
  //     debugPrint("Username: ${state.username}");
  //     debugPrint("Role: ${state.role}");
  //     debugPrint("Tea Garden ID: ${state.teaGardenId}");
  //     debugPrint("Health Center ID: ${state.healthCenterId}");
  //     debugPrint("Creche ID: ${state.crecheId}");
  //     debugPrint("Photos count: ${state.photos.length}");

  //     // TODO: Make actual API call
  //     // final response = await ref.read(apiServiceProvider).registerUser(data);

  //     // After successful submission, navigate to login screen
  //     // Show success message
  //     // Reset form if needed
  //   } catch (e) {
  //     debugPrint("Error submitting form: $e");
  //     // Handle error here
  //   } finally {
  //     state = state.copyWith(isSubmitting: false);
  //   }
  // }

  Future<void> submit(BuildContext? context) async {
    // Mark all fields as touched to show validation errors
    state = state.markAllTouched();

    if (!state.isValid) {
      debugPrint('Form validation failed');
      debugPrint('Role: ${state.role}');
      debugPrint('HealthCenterId: ${state.healthCenterId}');
      debugPrint('CrecheId: ${state.crecheId}');
      debugPrint('Photos count: ${state.photos.length}');
      debugPrint('Required photos: ${state.minPhotosRequired}');
      return;
    }

    // Set submitting state
    state = state.copyWith(isSubmitting: true, isSubmitted: true);

    try {
      // Prepare FormData for API submission
      final formData = FormData();

      // Add text fields
      formData.fields.addAll([
        MapEntry('username', state.username),
        MapEntry('password', state.password),
        MapEntry('nurse_name', state.nurseName),
        MapEntry('mobile_no', state.mobileNo),
        MapEntry('address', state.address),
        MapEntry('role', state.role?.toString().split('.').last ?? ''),
        MapEntry('tea_garden_id', state.teaGardenId ?? ''),
        MapEntry('qualification', state.qualification),
      ]);

      // Add health_center_id or creche_id based on role
      final bool isMedicalRole = state.role == Role.head_nurse ||
          state.role == Role.nurse ||
          state.role == Role.doctor;

      if (isMedicalRole && state.healthCenterId != null) {
        formData.fields
            .add(MapEntry('health_center_id', state.healthCenterId!));
      } else if (!isMedicalRole && state.crecheId != null) {
        formData.fields.add(MapEntry('creche_id', state.crecheId!));
      }

      // ✅ FOR NOW: Submit only the first photo
      // Later modify to submit multiple photos by uncommenting the loop
      if (state.photos.isNotEmpty) {
        final firstPhotoBase64 = state.photos.first;
        final bytes = base64Decode(firstPhotoBase64);

        final multipartFile = MultipartFile.fromBytes(
          bytes,
          filename: 'photo.jpg',
          contentType: DioMediaType.parse('image/jpeg'),
        );

        formData.files.add(MapEntry('photo', multipartFile));

        debugPrint("Submitting first photo (${bytes.length} bytes)");
      }

      // 🔄 FOR MULTIPLE PHOTOS LATER - Uncomment this section:
      /*
    // Submit multiple photos
    for (int i = 0; i < state.photos.length; i++) {
      final photoBase64 = state.photos[i];
      final bytes = base64Decode(photoBase64);
      
      final multipartFile = MultipartFile.fromBytes(
        bytes,
        filename: 'photo_${i + 1}.jpg',
        contentType: DioMediaType.parse('image/jpeg'),
      );
      
      formData.files.add(MapEntry('photos', multipartFile));
    }
    debugPrint("Submitting ${state.photos.length} photos");
    */

      debugPrint("Submitting registration form...");
      debugPrint("Username: ${state.username}");
      debugPrint("Role: ${state.role}");
      debugPrint("Tea Garden ID: ${state.teaGardenId}");
      debugPrint("Health Center ID: ${state.healthCenterId}");
      debugPrint("Creche ID: ${state.crecheId}");
      debugPrint("Total photos in list: ${state.photos.length}");
      debugPrint("Submitting photo: ${state.photos.isNotEmpty ? 'Yes' : 'No'}");

      // Make API call
      final response =
          await ref.read(apiServiceProvider).registerUser(formData);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final registerResponse = RegisterResponseModel.fromJson(response.data);

        debugPrint("Registration successful: ${registerResponse.message}");
        debugPrint("User ID: ${registerResponse.data.id}");
        debugPrint("Username: ${registerResponse.data.username}");
        debugPrint("Photo URL: ${registerResponse.data.photoUrl}");

        // Reset form after successful registration
        resetForm();
        // Show success message using bot_toast
        if (context != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Registration Successful!'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 2),
            ),
          );

          // Navigate to login screen
          Future.delayed(const Duration(seconds: 1), () {
            if (context.mounted) {
              Navigator.pop(context);
            }
          });
        }
      } else {
        throw Exception(
            'Registration failed with status code: ${response.statusCode}');
      }
    } on DioException catch (e) {
      debugPrint("DioError submitting form: $e");
      String errorMessage = 'Registration failed';

      if (e.response?.data != null) {
        final responseData = e.response?.data;
        if (responseData is Map) {
          errorMessage = responseData['message'] ??
              responseData['error'] ??
              'Registration failed. Please try again.';
        }
      } else if (e.message != null) {
        errorMessage = e.message!;
      }

      errorToast('Registration Error', errorMessage);
    } catch (e) {
      debugPrint("Error submitting form: $e");
      errorToast('Registration Error', e.toString());
    } finally {
      state = state.copyWith(isSubmitting: false);
    }
  }

// Add reset form method
  void resetForm() {
    state = const ProfileFormModel();
    _teaGardensAsync = null;
    _healthCentersAsync = null;
    _crechesAsync = null;
    _initializeListeners();
  }

  // Get selected tea garden object
  TeaGardenListModel? getSelectedTeaGarden() {
    if (state.teaGardenId == null) return null;
    return teaGardens.firstWhere(
      (g) => g.id.toString() == state.teaGardenId,
      // orElse: () => null,
    );
  }

  // Get selected health center object
  HealthCenterModel? getSelectedHealthCenter() {
    if (state.healthCenterId == null) return null;
    return healthCenters.firstWhere(
      (h) => h.id.toString() == state.healthCenterId,
      // orElse: () => null,
    );
  }

  // Get selected creche object
  CrecheListResponseModel? getSelectedCreche() {
    if (state.crecheId == null) return null;
    return creches.firstWhere(
      (c) => c.id.toString() == state.crecheId,
      // orElse: () => null,
    );
  }
}
