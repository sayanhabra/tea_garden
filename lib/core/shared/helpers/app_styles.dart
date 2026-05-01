import 'package:flutter/material.dart';
import 'package:tea_garden_project/core/shared/helpers/app_colors.dart';

var commonTextStyle = const TextStyle(
  // color: ColorName.textPrimary,
  fontSize: 16,
  color: AppColors.customBlue,
  // fontFamily: FontFamily.secondary,
  fontWeight: FontWeight.w400,
);

var questionStyle = const TextStyle(
  // color: ColorName.textSecondary,
  fontSize: 16,
  // fontFamily: FontFamily.secondary,
  fontWeight: FontWeight.w400,
);
var tabStyle = const TextStyle(
  color: AppColors.customBlue,
  fontSize: 20,
  // fontFamily: FontFamily.secondary,
  fontWeight: FontWeight.w600,
);
TextStyle boldTextStyle = const TextStyle(
  fontWeight: FontWeight.bold,
  color: AppColors.textPrimary,
  fontSize: 16,
);
TextStyle bodyMediumTextStyle = TextStyle(
  fontSize: 16,
  fontWeight: FontWeight.w600,
  color: Colors.blue,
);
TextStyle appBarStyle = TextStyle(
  color: AppColors.darkGreen,
  fontWeight: FontWeight.bold,
);

InputDecoration inputDecoration(String label) {
  return InputDecoration(
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(4),
      borderSide: const BorderSide(color: Colors.grey),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(4),
      borderSide: const BorderSide(color: Colors.grey),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(4),
      borderSide: const BorderSide(color: Colors.blue),
    ),
  );
}

InputDecoration datePickerInputDecoration(String label) {
  return InputDecoration(
    label: RichText(
      text: TextSpan(
        text: '$label ',
        style: const TextStyle(color: Colors.black),
        children: const [
          TextSpan(
            text: '*',
            style: TextStyle(color: Colors.red),
          ),
        ],
      ),
    ),
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(4),
      borderSide: const BorderSide(color: Colors.grey, width: 1),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(4),
      borderSide: const BorderSide(color: Colors.grey, width: 1),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(4),
      borderSide: const BorderSide(color: Colors.blue, width: 1),
    ),
    suffixIcon: const Icon(Icons.calendar_today, size: 20),
  );
}
