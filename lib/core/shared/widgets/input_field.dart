import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:tea_garden_project/core/shared/widgets/gap.dart';

class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    this.controller,
    this.borderRadius = 40,
    this.enabled = true,
    this.hint,
    this.hintStyle,
    this.label,
    this.suffix,
    this.errorText,
    this.prefixIcon,
    this.keyboardType,
    this.maxLength,
    this.minLines,
    this.textInputAction = TextInputAction.next,
    this.onFieldSubmitted,
    this.onSaved,
    this.textCapitalization = TextCapitalization.none,
    this.readOnly = false,
    this.onChanged,
    this.validator,
    this.autofocus = false,
    this.decoration,
    this.maxLines = 1,
    this.inputFormatters,
    this.onTap,
    this.borderSide,
    this.contentPadding,
    this.focusNode,
    this.fillColor = Colors.white,
    this.filled = true,
    this.floatingLabelBehavior,
    this.border,
    this.focusedBorder,
    this.errorBorder,
    this.enableInteractiveSelection,
    this.onTapOutside,
    this.counter = const Gap(0),
    this.borderColor,
    this.borderWidth = 1,
    this.textStyle,
    this.errorStyle,
    this.obscureText = false,
  });
  final TextEditingController? controller;
  final double borderRadius;
  final bool enabled;
  final String? hint;
  final TextStyle? hintStyle;
  final Widget? label;
  final Widget? suffix;
  final String? errorText;
  final Widget? prefixIcon;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final int? maxLength, minLines, maxLines;
  final void Function(String val)? onFieldSubmitted;
  final void Function(String val)? onChanged;
  final void Function(String? val)? onSaved;
  final TextCapitalization textCapitalization;
  final bool readOnly;
  final String? Function(String?)? validator;
  final bool autofocus;
  final InputDecoration? decoration;
  final List<TextInputFormatter>? inputFormatters;
  final void Function()? onTap;
  final BorderSide? borderSide;
  final EdgeInsetsGeometry? contentPadding;
  final FocusNode? focusNode;
  final Color? fillColor;
  final bool? filled;
  final FloatingLabelBehavior? floatingLabelBehavior;
  final InputBorder? border;
  final InputBorder? focusedBorder;
  final InputBorder? errorBorder;
  final bool? enableInteractiveSelection;
  final void Function(dynamic event)? onTapOutside;
  final Widget? counter;
  final Color? borderColor;
  final double borderWidth;
  final TextStyle? textStyle;
  final TextStyle? errorStyle;
  final bool obscureText;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      autocorrect: false,
      enableSuggestions: false,
      controller: controller,
      onTap: onTap,
      obscureText: obscureText,
      keyboardType: keyboardType,
      maxLength: maxLength,
      minLines: minLines,
      maxLines: maxLines,
      textInputAction: textInputAction,
      textCapitalization: textCapitalization,
      onFieldSubmitted: onFieldSubmitted,
      inputFormatters: inputFormatters,
      onChanged: onChanged,
      onSaved: onSaved,
      readOnly: readOnly,
      autofocus: autofocus,
      validator: validator,
      focusNode: focusNode,
      enableInteractiveSelection: enableInteractiveSelection,
      style: textStyle ?? const TextStyle(fontWeight: FontWeight.w500),
      onTapOutside:
          onTapOutside ??
          (event) {
            FocusScope.of(context).focusedChild?.unfocus();
          },
      autovalidateMode: AutovalidateMode.onUserInteraction, // Key setting

      decoration:
          decoration ??
          InputDecoration(
            fillColor: fillColor,
            filled: filled,
            contentPadding: contentPadding,
            counter: counter,
            errorStyle:
                errorStyle ?? const TextStyle(fontWeight: FontWeight.w500),
            border: border ?? _border,
            focusedBorder: focusedBorder ?? _border,
            errorBorder: errorBorder ?? _border,
            enabledBorder: _border,
            disabledBorder: _border,
            focusedErrorBorder: _border,
            enabled: enabled,
            label: label,
            floatingLabelStyle: const TextStyle(color: Colors.black),
            hintText: hint,
            hintStyle: hintStyle ?? const TextStyle(color: Colors.grey),
            suffixIcon: suffix,
            floatingLabelBehavior: floatingLabelBehavior,
            errorText: errorText,
            errorMaxLines: 3,
            prefixIcon: prefixIcon,
            alignLabelWithHint: true,
          ),
    );
  }

  InputBorder get _border => OutlineInputBorder(
    borderRadius: BorderRadius.circular(8),
    borderSide: BorderSide(
      color: borderColor ?? Colors.grey,
      width: borderWidth,
    ),
  );
}

enum Label { check, uncheck }

class InputLabel extends ConsumerWidget {
  const InputLabel({super.key, required this.text, this.provider});
  final String text;
  final ProviderListenable<bool>? provider;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(text),
        const Gap(8),
        Visibility(
          visible: provider == null ? false : ref.watch(provider!),
          child: SizedBox(height: 20, width: 20, child: Icon(Icons.check)),
        ),
      ],
    );
  }
}

class AppCheckbox extends HookWidget {
  const AppCheckbox({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.fillColor,
  });
  final String title;
  final bool value;
  final void Function(bool? val) onChanged;
  final WidgetStateProperty<Color?>? fillColor;
  @override
  Widget build(BuildContext context) {
    return CheckboxListTile.adaptive(
      side: const BorderSide(color: Colors.grey),
      fillColor: fillColor,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: Colors.grey),
        borderRadius: BorderRadius.circular(10),
      ),
      checkColor: Colors.white,
      activeColor: Colors.cyan,
      title: Text(title),
      value: value,
      onChanged: onChanged,
    );
  }
}

class AppDropDown<T> extends StatelessWidget {
  const AppDropDown({
    super.key,
    required this.items,
    required this.onChanged,
    this.decoration,
    this.borderRadius = 10,
    this.enabled = true,
    this.hint = "Please Select",
    this.label,
    this.suffix,
    this.suffixIcon,
    this.errorText,
    this.prefixIcon,
    this.value,
    this.validator,
    this.dropdownColor = Colors.white,
  });

  final List<DropdownMenuItem<T>>? items;
  final T? value;
  final void Function(T? value)? onChanged;
  final InputDecoration? decoration;
  final double borderRadius;
  final String? Function(T? value)? validator;
  final bool enabled;
  final String? hint;
  final Widget? label;
  final Widget? suffix;
  final Widget? suffixIcon;
  final String? errorText;
  final Widget? prefixIcon;
  final Color? dropdownColor;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      isExpanded: true,
      items: items,
      onChanged: enabled ? onChanged : null,
      value: value,
      validator: validator,
      dropdownColor: dropdownColor,
      style: TextStyle(
        color: enabled ? Colors.black : Colors.grey, // Disabled text color
        fontSize: 16,
      ),
      icon: Icon(Icons.arrow_drop_down, color: Colors.grey.shade700),
      decoration: decoration ?? _getDefaultDecoration(),
    );
  }

  InputDecoration _getDefaultDecoration() {
    return InputDecoration(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      constraints: const BoxConstraints(maxWidth: double.infinity),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        borderSide: BorderSide(color: Colors.grey.shade400),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        borderSide: BorderSide(color: Colors.blue.shade400, width: 2),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        borderSide: BorderSide(color: Colors.grey.shade400),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        borderSide: const BorderSide(color: Colors.red),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      filled: true,
      fillColor: enabled ? Colors.white : Colors.grey.shade100,
      enabled: enabled,
      label: label,
      floatingLabelStyle: const TextStyle(color: Color(0xFF5A5A5A)),
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey.shade600),
      suffix: suffix,
      suffixIcon: suffixIcon,
      errorText: errorText,
      errorMaxLines: 3,
      prefixIcon: prefixIcon,
      alignLabelWithHint: true,
    );
  }
}

class LowerCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return TextEditingValue(
      text: newValue.text.toLowerCase(),
      selection: newValue.selection,
    );
  }
}

class AppRadio<T> extends HookWidget {
  const AppRadio({
    super.key,
    this.title,
    this.subtitle,
    this.secondary,
    required this.groupValue,
    required this.onChanged,
    required this.value,
    this.tileColor = Colors.greenAccent,
  });
  final Widget? title;
  final Widget? subtitle;
  final Widget? secondary;
  final T groupValue;
  final T value;
  final void Function(T? val) onChanged;
  final Color? tileColor;

  @override
  Widget build(BuildContext context) {
    return RadioListTile<T>.adaptive(
      groupValue: groupValue,
      tileColor: tileColor,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: Colors.grey),
        borderRadius: BorderRadius.circular(10),
      ),
      activeColor: Colors.grey,
      title: title,
      subtitle: subtitle,
      secondary: secondary,
      value: value,
      onChanged: onChanged,
    );
  }
}

class WordLimitingTextInputFormatter extends TextInputFormatter {
  final int maxWords;

  WordLimitingTextInputFormatter(this.maxWords);

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final newText = newValue.text;
    final words = newText.split(RegExp(r"\s+"));

    if (words.length <= maxWords) {
      return newValue;
    } else {
      // Clamp the text to the allowed number of words
      final limitedText = words.sublist(0, maxWords).join(' ');
      return TextEditingValue(
        text: limitedText,
        selection: TextSelection.collapsed(offset: limitedText.length),
        composing: TextSelection.collapsed(offset: limitedText.length),
      );
    }
  }
}

class PriceTextInputFormatter extends TextInputFormatter {
  PriceTextInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (oldValue.text.isEmpty && newValue.text.startsWith("0")) {
      return TextEditingValue(text: "");
    }
    return newValue;
  }
}

class NoSpecialCharactersFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final pattern = RegExp(r'^[a-zA-Z0-9 ]*$');

    if (pattern.hasMatch(newValue.text)) {
      return newValue;
    } else {
      return oldValue;
    }
  }
}
