// lib/features/auth/domain/models/registration_form_model.dart

import 'package:flutter/material.dart';

enum Role { head_nurse, nurse, doctor, attendant, super_attendant }

class ProfileFormModel {
  final String username;
  final String password;
  final String nurseName;
  final String mobileNo;
  final String address;
  final Role? role;
  final String? healthCenterId;
  final String? crecheId;
  final List<String> photos;
  final String? teaGardenId;
  final String qualification;

  // Validation flags
  final bool isSubmitting;
  final bool isSubmitted;
  final bool showValidationErrors;

  // Touched flags
  final bool usernameTouched;
  final bool passwordTouched;
  final bool nurseNameTouched;
  final bool mobileNoTouched;
  final bool addressTouched;
  final bool roleTouched;
  final bool healthCenterTouched;
  final bool crecheTouched;
  final bool teaGardenTouched;
  final bool qualificationTouched;

  const ProfileFormModel({
    this.username = '',
    this.password = '',
    this.nurseName = '',
    this.mobileNo = '',
    this.address = '',
    this.role,
    this.healthCenterId,
    this.crecheId,
    this.photos = const [],
    this.teaGardenId,
    this.qualification = '',
    this.isSubmitting = false,
    this.isSubmitted = false,
    this.showValidationErrors = false,
    this.usernameTouched = false,
    this.passwordTouched = false,
    this.nurseNameTouched = false,
    this.mobileNoTouched = false,
    this.addressTouched = false,
    this.roleTouched = false,
    this.healthCenterTouched = false,
    this.crecheTouched = false,
    this.teaGardenTouched = false,
    this.qualificationTouched = false,
  });

  // Helper method to get min photos required for role
  int get minPhotosRequired {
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
        return 0;
    }
  }

  // Helper method to get max photos allowed for role
  int get maxPhotosAllowed {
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
        return 2;
    }
  }

  // ── Validation Methods ─────────────────────────────────────────

  String? get usernameError {
    if (!usernameTouched && !showValidationErrors) return null;
    if (username.trim().isEmpty) return 'Username is required';
    if (username.length < 4) return 'Minimum 4 characters required';
    if (username.length > 20) return 'Maximum 20 characters allowed';
    if (!RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(username)) {
      return 'Only letters, numbers, and underscores allowed';
    }
    return null;
  }

  String? get passwordError {
    if (!passwordTouched && !showValidationErrors) return null;
    if (password.isEmpty) return 'Password is required';
    if (password.length < 6) return 'Minimum 6 characters required';
    if (password.length > 30) return 'Maximum 30 characters allowed';
    return null;
  }

  String? get nurseNameError {
    if (!nurseNameTouched && !showValidationErrors) return null;
    if (nurseName.trim().isEmpty) return 'Name is required';
    if (nurseName.length < 2) return 'Minimum 2 characters required';
    if (nurseName.length > 50) return 'Maximum 50 characters allowed';
    return null;
  }

  String? get mobileNoError {
    if (!mobileNoTouched && !showValidationErrors) return null;
    if (mobileNo.trim().isEmpty) return 'Mobile number is required';
    final digits = mobileNo.replaceAll(RegExp(r'\D'), '');
    if (digits.length != 10) return 'Enter valid 10-digit number';
    return null;
  }

  String? get addressError {
    if (!addressTouched && !showValidationErrors) return null;
    if (address.trim().isEmpty) return 'Address is required';
    if (address.length < 5) return 'Please enter a valid address';
    return null;
  }

  String? get roleError {
    if (!roleTouched && !showValidationErrors) return null;
    if (role == null) return 'Please select a role';
    return null;
  }

  String? get healthCenterError {
    if (!healthCenterTouched && !showValidationErrors) return null;
    if (healthCenterId == null || healthCenterId!.isEmpty) {
      return 'Please select a Health Center';
    }
    return null;
  }

  String? get crecheError {
    if (!crecheTouched && !showValidationErrors) return null;
    if (crecheId == null || crecheId!.isEmpty) {
      return 'Please select a Creche';
    }
    return null;
  }

  String? get teaGardenError {
    if (!teaGardenTouched && !showValidationErrors) return null;
    if (teaGardenId == null || teaGardenId!.isEmpty) {
      return 'Please select a Tea Garden';
    }
    return null;
  }

  String? get qualificationError {
    if (!qualificationTouched && !showValidationErrors) return null;
    if (qualification.trim().isEmpty) return 'Qualification is required';
    if (qualification.length < 2) return 'Please enter valid qualification';
    return null;
  }

  String? get photoError {
    if (!showValidationErrors) return null;
    if (photos.isEmpty) {
      return 'Please add at least ${minPhotosRequired} photo${minPhotosRequired > 1 ? 's' : ''}';
    }
    if (photos.length < minPhotosRequired) {
      return 'Please add ${minPhotosRequired - photos.length} more photo${(minPhotosRequired - photos.length) > 1 ? 's' : ''}. Minimum ${minPhotosRequired} photos required for ${_getRoleDisplayName()}';
    }
    return null;
  }

  bool get isValid {
    // Role-specific validation
    bool roleSpecificValid = true;

    if (role == Role.head_nurse || role == Role.nurse || role == Role.doctor) {
      // Medical roles require health_center_id
      roleSpecificValid = healthCenterId != null && healthCenterId!.isNotEmpty;
      debugPrint(
          'Medical role validation - HealthCenterId: $healthCenterId, Valid: $roleSpecificValid');
    } else if (role == Role.attendant || role == Role.super_attendant) {
      // Attendant roles require creche_id
      roleSpecificValid = crecheId != null && crecheId!.isNotEmpty;
      debugPrint(
          'Attendant role validation - CrecheId: $crecheId, Valid: $roleSpecificValid');
    }

    // Photo validation
    bool photosValid = photos.length >= minPhotosRequired;
    debugPrint(
        'Photo validation - Count: ${photos.length}, Required: $minPhotosRequired, Valid: $photosValid');

    // Individual field validation
    final isUsernameValid = usernameError == null;
    final isPasswordValid = passwordError == null;
    final isNurseNameValid = nurseNameError == null;
    final isMobileNoValid = mobileNoError == null;
    final isAddressValid = addressError == null;
    final isRoleValid = roleError == null;
    final isTeaGardenValid = teaGardenError == null;
    final isQualificationValid = qualificationError == null;
    final isPhotoValid = photoError == null;

    debugPrint('Username valid: $isUsernameValid');
    debugPrint('Password valid: $isPasswordValid');
    debugPrint('NurseName valid: $isNurseNameValid');
    debugPrint('MobileNo valid: $isMobileNoValid');
    debugPrint('Address valid: $isAddressValid');
    debugPrint('Role valid: $isRoleValid');
    debugPrint('TeaGarden valid: $isTeaGardenValid');
    debugPrint('Qualification valid: $isQualificationValid');
    debugPrint('Photo valid: $isPhotoValid');
    debugPrint('Role specific valid: $roleSpecificValid');
    debugPrint('Photos valid: $photosValid');

    final isValid = isUsernameValid &&
        isPasswordValid &&
        isNurseNameValid &&
        isMobileNoValid &&
        isAddressValid &&
        isRoleValid &&
        isTeaGardenValid &&
        isQualificationValid &&
        isPhotoValid &&
        roleSpecificValid &&
        photosValid;

    debugPrint('Final isValid result: $isValid');

    // Also check if required fields are not empty (redundant but safe)
    final hasRequiredStrings = username.isNotEmpty &&
        password.isNotEmpty &&
        nurseName.isNotEmpty &&
        mobileNo.isNotEmpty &&
        address.isNotEmpty &&
        role != null &&
        teaGardenId != null &&
        teaGardenId!.isNotEmpty &&
        qualification.isNotEmpty &&
        photos.isNotEmpty;

    debugPrint('Required strings present: $hasRequiredStrings');

    return isValid && hasRequiredStrings;
  }

  String _getRoleDisplayName() {
    switch (role) {
      case Role.head_nurse:
        return 'Head Nurse';
      case Role.nurse:
        return 'Nurse';
      case Role.doctor:
        return 'Doctor';
      case Role.attendant:
        return 'Attendant';
      case Role.super_attendant:
        return 'Super Attendant';
      default:
        return 'this role';
    }
  }

  // Helper method to mark all fields as touched for validation
  ProfileFormModel markAllTouched() {
    return copyWith(
      usernameTouched: true,
      passwordTouched: true,
      nurseNameTouched: true,
      mobileNoTouched: true,
      addressTouched: true,
      roleTouched: true,
      healthCenterTouched: true,
      crecheTouched: true,
      teaGardenTouched: true,
      qualificationTouched: true,
      showValidationErrors: true,
    );
  }

  // ── copyWith ─────────────────────────────────────────

  ProfileFormModel copyWith({
    String? username,
    String? password,
    String? nurseName,
    String? mobileNo,
    String? address,
    Role? role,
    String? healthCenterId,
    String? crecheId,
    List<String>? photos,
    String? teaGardenId,
    String? qualification,
    bool? isSubmitting,
    bool? isSubmitted,
    bool? showValidationErrors,
    bool? usernameTouched,
    bool? passwordTouched,
    bool? nurseNameTouched,
    bool? mobileNoTouched,
    bool? addressTouched,
    bool? roleTouched,
    bool? healthCenterTouched,
    bool? crecheTouched,
    bool? teaGardenTouched,
    bool? qualificationTouched,
    bool clearPhotos = false,
  }) {
    return ProfileFormModel(
      username: username ?? this.username,
      password: password ?? this.password,
      nurseName: nurseName ?? this.nurseName,
      mobileNo: mobileNo ?? this.mobileNo,
      address: address ?? this.address,
      role: role ?? this.role,
      healthCenterId: healthCenterId ?? this.healthCenterId,
      crecheId: crecheId ?? this.crecheId,
      teaGardenId: teaGardenId ?? this.teaGardenId,
      qualification: qualification ?? this.qualification,
      photos: clearPhotos ? [] : (photos ?? this.photos),
      isSubmitting: isSubmitting ?? this.isSubmitting,
      isSubmitted: isSubmitted ?? this.isSubmitted,
      showValidationErrors: showValidationErrors ?? this.showValidationErrors,
      usernameTouched: usernameTouched ?? this.usernameTouched,
      passwordTouched: passwordTouched ?? this.passwordTouched,
      nurseNameTouched: nurseNameTouched ?? this.nurseNameTouched,
      mobileNoTouched: mobileNoTouched ?? this.mobileNoTouched,
      addressTouched: addressTouched ?? this.addressTouched,
      roleTouched: roleTouched ?? this.roleTouched,
      healthCenterTouched: healthCenterTouched ?? this.healthCenterTouched,
      crecheTouched: crecheTouched ?? this.crecheTouched,
      teaGardenTouched: teaGardenTouched ?? this.teaGardenTouched,
      qualificationTouched: qualificationTouched ?? this.qualificationTouched,
    );
  }
}
