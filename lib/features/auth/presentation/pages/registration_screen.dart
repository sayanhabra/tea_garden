import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tea_garden_project/core/shared/helpers/app_colors.dart';
import 'package:tea_garden_project/core/shared/widgets/api_widgets.dart';
import 'package:tea_garden_project/core/shared/widgets/custom_button.dart';
import 'package:tea_garden_project/core/shared/widgets/custom_form_fields.dart';
import 'package:tea_garden_project/core/shared/widgets/multi_image_picker.dart';
import 'package:tea_garden_project/features/auth/domain/models/creche_list_response_model.dart';
import 'package:tea_garden_project/features/auth/domain/models/health_center_model.dart';
import 'package:tea_garden_project/features/auth/domain/models/registration_form_model.dart';
import 'package:tea_garden_project/features/auth/domain/models/tea_garden_list_model.dart';
import 'package:tea_garden_project/features/auth/presentation/controllers/auth_providers.dart';
import 'package:tea_garden_project/features/auth/presentation/controllers/registration_notifire.dart';
import 'package:tea_garden_project/features/auth/widgets/custom_app_bar.dart';

class RegistrationScreen extends ConsumerWidget {
  const RegistrationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(profileProvider);
    final notifier = ref.watch(profileProvider.notifier);

    // // Listen for registration completion
    // ref.listen(profileProvider, (previous, next) {
    //   // Check if registration just completed
    //   if (previous?.isSubmitting == true &&
    //       next.isSubmitting == false &&
    //       next.isSubmitted == true) {
    //     if (next.isValid) {
    //       // Success
    //       ScaffoldMessenger.of(context).showSnackBar(
    //         const SnackBar(
    //           content: Text('Registration Successful!'),
    //           backgroundColor: Colors.green,
    //           duration: Duration(seconds: 2),
    //         ),
    //       );

    //       // Pop back after delay
    //       Future.delayed(const Duration(seconds: 1), () {
    //         if (context.mounted) {
    //           Navigator.pop(context); // or context.pop() for GoRouter
    //         }
    //       });
    //     } else {
    //       // Failed - don't pop, stay on form to show errors
    //       ScaffoldMessenger.of(context).showSnackBar(
    //         const SnackBar(
    //           content: Text('Please fix the errors above'),
    //           backgroundColor: Colors.orange,
    //         ),
    //       );
    //     }
    //   }
    // });

    return Scaffold(
      appBar: const CustomAppBar(
        title: 'Registration',
        titleColor: AppColors.white,
        gradient: GradientAppBarStyles.teaGardenGradient,
        showBackButton: true,
      ),
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.green[50]!, Colors.white],
              ),
            ),
          ),
          if (state.isSubmitting)
            Container(
              color: Colors.black.withOpacity(0.5),
              child: const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            ),
          SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Initial Fields Container (Role and Tea Garden only)
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        spreadRadius: 2,
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      // Role Dropdown
                      BuildDropdownField<Role>(
                        label: 'Role',
                        icon: Icons.work_outline,
                        value: state.role,
                        items: Role.values,
                        errorText: state.roleError,
                        onChanged: notifier.updateRole,
                        displayName: (role) => _getRoleDisplayName(role),
                        isRequired: true,
                      ),
                      const SizedBox(height: 15),

                      // Tea Garden Dropdown
                      TeaGardenListWidget(state: state, notifier: notifier),
                    ],
                  ),
                ),

                // Show remaining form only if role and tea garden are selected
                if (state.role != null &&
                    state.teaGardenId != null &&
                    state.teaGardenId!.isNotEmpty)
                  Column(
                    children: [
                      const SizedBox(height: 20),

                      // Rest of the Form
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.1),
                              spreadRadius: 2,
                              blurRadius: 10,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            // Multi Image Picker Section

                            MultiImagePicker(
                              images: state.photos,
                              onImagesChanged: notifier.updatePhotos,
                              maxImages: state.maxPhotosAllowed,
                              minImages: state.minPhotosRequired,
                              label: 'Profile Photos',
                              icon: Icons.photo_library,
                              isRequired: true,
                              errorText: null,
                            ),
                            if (state.photoError != null &&
                                state.showValidationErrors)
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  state.photoError!,
                                  style: const TextStyle(
                                      color: Colors.red, fontSize: 12),
                                ),
                              ),
                            const SizedBox(height: 20),

                            // Username
                            BuildTextField(
                              label: 'Username',
                              icon: Icons.person_outline,
                              errorText: state.showValidationErrors
                                  ? state.usernameError
                                  : null,
                              onChanged: notifier.updateUsername,
                              hint: 'Enter username',
                              isRequired: true,
                            ),
                            const SizedBox(height: 15),

                            // Password
                            BuildTextField(
                              label: 'Password',
                              icon: Icons.lock_outline,
                              errorText: state.passwordError,
                              onChanged: notifier.updatePassword,
                              obscureText: true,
                              hint: 'Enter password',
                              isRequired: true,
                            ),
                            const SizedBox(height: 15),

                            // Nurse Name
                            BuildTextField(
                              label: 'Full Name',
                              icon: Icons.badge_outlined,
                              errorText: state.nurseNameError,
                              onChanged: notifier.updateName,
                              hint: 'Enter full name',
                              isRequired: true,
                            ),
                            const SizedBox(height: 15),

                            // Mobile
                            BuildTextField(
                              label: 'Mobile Number',
                              icon: Icons.phone_android_outlined,
                              errorText: state.mobileNoError,
                              onChanged: notifier.updateMobile,
                              keyboardType: TextInputType.phone,
                              hint: 'Enter 10-digit number',
                              isRequired: true,
                              maxLength: 10,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                            ),
                            const SizedBox(height: 15),

                            // Address
                            BuildTextField(
                              label: 'Address',
                              icon: Icons.location_on_outlined,
                              errorText: state.addressError,
                              onChanged: notifier.updateAddress,
                              maxLines: 2,
                              hint: 'Enter complete address',
                              isRequired: true,
                            ),
                            const SizedBox(height: 15),

                            // Conditionally show Health Center or Creche based on role
                            _buildRoleSpecificField(state, notifier),
                            const SizedBox(height: 15),

                            // Qualification
                            BuildTextField(
                              label: 'Qualification',
                              icon: Icons.school_outlined,
                              errorText: state.qualificationError,
                              onChanged: notifier.updateQualification,
                              hint: 'Enter educational qualification',
                              isRequired: true,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Submit Button
                      CustomButton(
                        text: 'Register',
                        onPressed: () => notifier.submit(context),
                        isLoading: state.isSubmitting,
                        isEnabled: !state.isSubmitting,
                        backgroundColor: Colors.green[700],
                        textColor: Colors.white,
                        width: double.infinity,
                        height: 52,
                        borderRadius: 12,
                        elevation: 2,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ],
                  ),

                // Show message if role is selected but tea garden is not
                if (state.role != null &&
                    (state.teaGardenId == null || state.teaGardenId!.isEmpty))
                  Container(
                    margin: const EdgeInsets.only(top: 20),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.orange[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.orange[300]!),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.orange[700]),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Please select a tea garden to continue registration',
                            style: TextStyle(color: Colors.orange[800]),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoleSpecificField(
      ProfileFormModel state, ProfileNotifier notifier) {
    // Check if role requires Health Center or Creche
    final bool isMedicalRole = state.role == Role.head_nurse ||
        state.role == Role.nurse ||
        state.role == Role.doctor;

    final bool isAttendantRole =
        state.role == Role.attendant || state.role == Role.super_attendant;

    if (state.teaGardenId == null || state.teaGardenId!.isEmpty) {
      return const SelectTeaGardenFirstWarningWidget();
    }

    if (isMedicalRole) {
      return HealthCareListWidget(state: state, notifier: notifier);
    } else if (isAttendantRole) {
      return CrecheListWidget(state: state, notifier: notifier);
    }

    return const SizedBox.shrink();
  }

  String _getRoleDisplayName(Role role) {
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
    }
  }
}

// Keep your existing widget classes (TeaGardenListWidget,
// SelectTeaGardenFirstWarningWidget, HealthCareListWidget, CrecheListWidget)

class TeaGardenListWidget extends ConsumerWidget {
  const TeaGardenListWidget({
    super.key,
    required this.state,
    required this.notifier,
  });

  final ProfileFormModel state;
  final ProfileNotifier notifier;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ApiStateWidget<List<TeaGardenListModel>>(
      provider: teaGardensListProvider,
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Center(
          child: SizedBox(
            height: 24,
            width: 24,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      ),
      error: (error, retry) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.red),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            const Icon(Icons.error, color: Colors.red),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Failed to load tea gardens: ${error.toString()}',
                style: const TextStyle(color: Colors.red, fontSize: 14),
              ),
            ),
            TextButton(
              onPressed: retry,
              style: TextButton.styleFrom(
                foregroundColor: Colors.green[700],
              ),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
      empty: () => Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(10),
          color: Colors.grey[50],
        ),
        child: Row(
          children: [
            Icon(Icons.warning_amber_rounded,
                size: 20, color: Colors.orange[600]),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'No tea gardens available',
                style: TextStyle(color: Colors.grey[600], fontSize: 14),
              ),
            ),
          ],
        ),
      ),
      data: (teaGardens, ref) {
        final selectedTeaGarden = state.teaGardenId != null
            ? teaGardens.firstWhere(
                (g) => g.id.toString() == state.teaGardenId,
                // orElse: () => null,
              )
            : null;

        return BuildDropdownField<TeaGardenListModel>(
          label: 'Tea Garden',
          icon: Icons.grass_outlined,
          value: selectedTeaGarden,
          items: teaGardens,
          errorText: state.showValidationErrors && state.teaGardenId == null
              ? 'Please select a tea garden'
              : null,
          onChanged: (garden) {
            notifier.updateTeaGarden(garden?.id.toString());
          },
          displayName: (garden) => garden.teaGardenName,
          isRequired: true,
        );
      },
    );
  }
}

class SelectTeaGardenFirstWarningWidget extends StatelessWidget {
  const SelectTeaGardenFirstWarningWidget({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(10),
        color: Colors.grey[50],
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Please select a tea garden first',
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}

class HealthCareListWidget extends ConsumerWidget {
  const HealthCareListWidget({
    super.key,
    required this.state,
    required this.notifier,
  });

  final ProfileFormModel state;
  final ProfileNotifier notifier;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Check if tea garden is selected
    if (state.teaGardenId == null || state.teaGardenId!.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(10),
          color: Colors.grey[50],
        ),
        child: Row(
          children: [
            Icon(Icons.info_outline, size: 20, color: Colors.grey[600]),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Please select a tea garden first',
                style: TextStyle(color: Colors.grey[600], fontSize: 14),
              ),
            ),
          ],
        ),
      );
    }

    return ApiStateWidget<List<HealthCenterModel>>(
      provider: healthCentersProvider(int.parse(state.teaGardenId!)),
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Center(
          child: SizedBox(
            height: 24,
            width: 24,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      ),
      error: (error, retry) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.red),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            const Icon(Icons.error, color: Colors.red),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Failed to load health centers: ${error.toString()}',
                style: const TextStyle(color: Colors.red, fontSize: 14),
              ),
            ),
            TextButton(
              onPressed: retry,
              style: TextButton.styleFrom(
                foregroundColor: Colors.green[700],
              ),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
      empty: () => Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(10),
          color: Colors.grey[50],
        ),
        child: Row(
          children: [
            Icon(Icons.info_outline, size: 20, color: Colors.grey[600]),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'No health centers available for this tea garden',
                style: TextStyle(color: Colors.grey[600], fontSize: 14),
              ),
            ),
          ],
        ),
      ),
      data: (healthCenters, ref) {
        final selectedHealthCenter = state.healthCenterId != null
            ? healthCenters.firstWhere(
                (c) => c.id.toString() == state.healthCenterId,
                // orElse: () => null,
              )
            : null;

        return BuildDropdownField<HealthCenterModel>(
          label: 'Health Center',
          icon: Icons.local_hospital_outlined,
          value: selectedHealthCenter,
          items: healthCenters,
          errorText: state.showValidationErrors && state.healthCenterId == null
              ? 'Please select a health center'
              : null,
          onChanged: (center) {
            notifier.updateHealthCenter(center?.id.toString());
          },
          displayName: (center) => center.healthCenterName,
          isRequired: true,
        );
      },
    );
  }
}

class CrecheListWidget extends ConsumerWidget {
  const CrecheListWidget({
    super.key,
    required this.state,
    required this.notifier,
  });

  final ProfileFormModel state;
  final ProfileNotifier notifier;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Check if tea garden is selected
    if (state.teaGardenId == null || state.teaGardenId!.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(10),
          color: Colors.grey[50],
        ),
        child: Row(
          children: [
            Icon(Icons.info_outline, size: 20, color: Colors.grey[600]),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Please select a tea garden first',
                style: TextStyle(color: Colors.grey[600], fontSize: 14),
              ),
            ),
          ],
        ),
      );
    }

    return ApiStateWidget<List<CrecheListResponseModel>>(
      provider: crecheListProvider(int.parse(state.teaGardenId!)),
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Center(
          child: SizedBox(
            height: 24,
            width: 24,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      ),
      error: (error, retry) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.red),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            const Icon(Icons.error, color: Colors.red),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Failed to load creches: ${error.toString()}',
                style: const TextStyle(color: Colors.red, fontSize: 14),
              ),
            ),
            TextButton(
              onPressed: retry,
              style: TextButton.styleFrom(
                foregroundColor: Colors.green[700],
              ),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
      empty: () => Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(10),
          color: Colors.grey[50],
        ),
        child: Row(
          children: [
            Icon(Icons.info_outline, size: 20, color: Colors.grey[600]),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'No creches available for this tea garden',
                style: TextStyle(color: Colors.grey[600], fontSize: 14),
              ),
            ),
          ],
        ),
      ),
      data: (creches, ref) {
        final selectedCreche = state.crecheId != null
            ? creches.firstWhere(
                (c) => c.id.toString() == state.crecheId,
                // orElse: () => null,
              )
            : null;

        return BuildDropdownField<CrecheListResponseModel>(
          label: 'Creche',
          icon: Icons.child_care,
          value: selectedCreche,
          items: creches,
          errorText: state.showValidationErrors && state.crecheId == null
              ? 'Please select a creche'
              : null,
          onChanged: (creche) {
            notifier.updateCreche(creche?.id.toString());
          },
          displayName: (creche) => creche.crecheName,
          isRequired: true,
        );
      },
    );
  }
}
