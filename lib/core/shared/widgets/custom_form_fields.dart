// lib/core/shared/widgets/custom_form_fields.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tea_garden_project/core/shared/helpers/app_colors.dart';

// lib/core/shared/widgets/custom_form_fields.dart

class BuildTextField extends StatelessWidget {
  final String label;
  final IconData? icon;
  final String? hint;
  final String? errorText;
  final String? initialValue;
  final ValueChanged<String> onChanged;
  final ValueChanged<String>? onSubmitted;
  final FormFieldValidator<String>? validator;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final bool obscureText;
  final bool readOnly;
  final bool enabled;
  final int maxLines;
  final int? minLines;
  final int maxLength;
  final bool showCounter;
  final Widget? suffixIcon;
  final Widget? prefixIcon;
  final VoidCallback? onTap;
  final FocusNode? focusNode;
  final TextCapitalization textCapitalization;
  final List<TextInputFormatter>? inputFormatters;
  final Color? fillColor;
  final Color? borderColor;
  final Color? focusedBorderColor;
  final Color? errorBorderColor;
  final double borderRadius;
  final EdgeInsetsGeometry contentPadding;
  final bool isRequired;
  // Added themeColor
  final Color themeColor;

  const BuildTextField({
    super.key,
    required this.label,
    this.icon,
    this.hint,
    this.errorText,
    this.initialValue,
    required this.onChanged,
    this.onSubmitted,
    this.validator,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.next,
    this.obscureText = false,
    this.readOnly = false,
    this.enabled = true,
    this.maxLines = 1,
    this.minLines,
    this.maxLength = 255,
    this.showCounter = false,
    this.suffixIcon,
    this.prefixIcon,
    this.onTap,
    this.focusNode,
    this.textCapitalization = TextCapitalization.none,
    this.inputFormatters,
    this.fillColor,
    this.borderColor,
    this.focusedBorderColor,
    this.errorBorderColor,
    this.borderRadius = 10,
    this.contentPadding =
        const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    this.isRequired = false,
    this.themeColor = const Color(0xFF424242), // Default Dark Grey
  });

  @override
  Widget build(BuildContext context) {
    // Determine the border color based on themeColor if not explicitly provided
    final effectiveBorderColor = borderColor ?? themeColor.withOpacity(0.5);
    final effectiveFocusColor = focusedBorderColor ?? themeColor;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 20, color: themeColor),
              const SizedBox(width: 8),
            ],
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: themeColor,
                fontSize: 14,
              ),
            ),
            if (isRequired)
              const Text(
                ' *',
                style:
                    TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
              ),
          ],
        ),
        const SizedBox(height: 8),
        TextFormField(
          initialValue: initialValue,
          focusNode: focusNode,
          obscureText: obscureText,
          readOnly: readOnly,
          enabled: enabled,
          style: TextStyle(color: themeColor, fontSize: 14), // Input text color
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          maxLines: maxLines,
          minLines: minLines,
          maxLength: maxLength,
          textCapitalization: textCapitalization,
          inputFormatters: inputFormatters,
          onTap: onTap,
          onFieldSubmitted: onSubmitted,
          onChanged: onChanged,
          validator: (value) {
            if (validator != null) return validator!(value);
            if (isRequired && (value == null || value.trim().isEmpty)) {
              return '$label is required';
            }
            return null;
          },
          decoration: InputDecoration(
            hintText: hint,
            hintStyle:
                TextStyle(color: themeColor.withOpacity(0.4), fontSize: 14),
            errorText: errorText,
            counterStyle: TextStyle(color: themeColor.withOpacity(0.6)),
            counterText: showCounter ? null : '',
            filled: fillColor != null,
            fillColor: fillColor,
            suffixIcon: suffixIcon,
            prefixIcon: prefixIcon,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(borderRadius),
              borderSide: BorderSide(color: effectiveBorderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(borderRadius),
              borderSide: BorderSide(color: effectiveBorderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(borderRadius),
              borderSide: BorderSide(color: effectiveFocusColor, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(borderRadius),
              borderSide: BorderSide(color: errorBorderColor ?? Colors.red),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(borderRadius),
              borderSide:
                  BorderSide(color: errorBorderColor ?? Colors.red, width: 2),
            ),
            contentPadding: contentPadding,
          ),
        ),
      ],
    );
  }
}

/// Reusable Dropdown Field Widget
class BuildDropdownField<T> extends StatelessWidget {
  final String label;
  final IconData? icon;
  final T? value;
  final List<T> items;
  final String? errorText;
  final ValueChanged<T?> onChanged;
  final String Function(T) displayName;
  final String? hint;
  final bool isRequired;
  final bool isExpanded;
  final Color? borderColor;
  final Color? focusedBorderColor;
  final Color? errorBorderColor;
  final double borderRadius;
  final EdgeInsetsGeometry contentPadding;
  final Widget? prefix;
  final bool enabled;
  final DropdownButtonHideUnderline? underline;

  const BuildDropdownField({
    super.key,
    required this.label,
    this.icon,
    required this.value,
    required this.items,
    this.errorText,
    required this.onChanged,
    required this.displayName,
    this.hint,
    this.isRequired = false,
    this.isExpanded = true,
    this.borderColor,
    this.focusedBorderColor,
    this.errorBorderColor,
    this.borderRadius = 10,
    this.contentPadding = const EdgeInsets.symmetric(
      horizontal: 16,
      vertical: 0,
    ),
    this.prefix,
    this.enabled = true,
    this.underline,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 20, color: AppColors.primaryGreen),
              const SizedBox(width: 8),
            ],
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.grey[800],
                fontSize: 14,
              ),
            ),
            if (isRequired)
              const Text(
                ' *',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<T>(
          value: value,
          isExpanded: isExpanded,
          isDense: true,
          // enabled: enabled,
          // underline: underline,
          decoration: InputDecoration(
            errorText: errorText,
            hintText: hint ?? 'Select $label',
            hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
            prefix: prefix,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(borderRadius),
              borderSide: BorderSide(color: borderColor ?? Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(borderRadius),
              borderSide: BorderSide(color: borderColor ?? Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(borderRadius),
              borderSide: BorderSide(
                color: focusedBorderColor ?? AppColors.primaryGreen,
                width: 2,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(borderRadius),
              borderSide: BorderSide(color: errorBorderColor ?? Colors.red),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(borderRadius),
              borderSide: BorderSide(
                color: errorBorderColor ?? Colors.red,
                width: 2,
              ),
            ),
            contentPadding: contentPadding,
          ),
          items: items.map((item) {
            return DropdownMenuItem<T>(
              value: item,
              child: Text(
                displayName(item),
                style: const TextStyle(fontSize: 14),
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: enabled ? onChanged : null,
          selectedItemBuilder: (context) {
            return items.map((item) {
              return Container(
                alignment: Alignment.centerLeft,
                child: Text(
                  displayName(item),
                  style: const TextStyle(fontSize: 14),
                  overflow: TextOverflow.ellipsis,
                ),
              );
            }).toList();
          },
        ),
      ],
    );
  }
}

/// Reusable Searchable Dropdown Field (for large lists)
class BuildSearchableDropdownField<T> extends StatefulWidget {
  final String label;
  final IconData? icon;
  final T? value;
  final List<T> items;
  final String? errorText;
  final ValueChanged<T?> onChanged;
  final String Function(T) displayName;
  final String? hint;
  final bool isRequired;
  final bool isExpanded;
  final bool enabled;
  final Widget? prefix;

  const BuildSearchableDropdownField({
    super.key,
    required this.label,
    this.icon,
    required this.value,
    required this.items,
    this.errorText,
    required this.onChanged,
    required this.displayName,
    this.hint,
    this.isRequired = false,
    this.isExpanded = true,
    this.enabled = true,
    this.prefix,
  });

  @override
  State<BuildSearchableDropdownField<T>> createState() =>
      _BuildSearchableDropdownFieldState<T>();
}

class _BuildSearchableDropdownFieldState<T>
    extends State<BuildSearchableDropdownField<T>> {
  final TextEditingController _searchController = TextEditingController();
  List<T> _filteredItems = [];

  @override
  void initState() {
    super.initState();
    _filteredItems = widget.items;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterItems(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredItems = widget.items;
      } else {
        _filteredItems = widget.items.where((item) {
          return widget
              .displayName(item)
              .toLowerCase()
              .contains(query.toLowerCase());
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (widget.icon != null) ...[
              Icon(widget.icon, size: 20, color: AppColors.primaryGreen),
              const SizedBox(width: 8),
            ],
            Text(
              widget.label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.grey[800],
                fontSize: 14,
              ),
            ),
            if (widget.isRequired)
              const Text(
                ' *',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: widget.enabled ? () => _showSearchDialog(context) : null,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              border: Border.all(
                color:
                    widget.errorText != null ? Colors.red : Colors.grey[300]!,
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    widget.value != null
                        ? widget.displayName(widget.value!)
                        : widget.hint ?? 'Select ${widget.label}',
                    style: TextStyle(
                      color: widget.value != null
                          ? Colors.black
                          : Colors.grey[400],
                      fontSize: 14,
                    ),
                  ),
                ),
                Icon(Icons.arrow_drop_down, color: Colors.grey[600]),
              ],
            ),
          ),
        ),
        if (widget.errorText != null)
          Padding(
            padding: const EdgeInsets.only(top: 4, left: 12),
            child: Text(
              widget.errorText!,
              style: const TextStyle(color: Colors.red, fontSize: 12),
            ),
          ),
      ],
    );
  }

  void _showSearchDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Container(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: _searchController,
                      autofocus: true,
                      decoration: InputDecoration(
                        hintText: 'Search...',
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                      onChanged: (query) {
                        setStateDialog(() {
                          _filterItems(query);
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: _filteredItems.length,
                        itemBuilder: (context, index) {
                          final item = _filteredItems[index];
                          return ListTile(
                            title: Text(widget.displayName(item)),
                            onTap: () {
                              widget.onChanged(item);
                              Navigator.pop(context);
                              _searchController.clear();
                              _filterItems('');
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    ).then((_) {
      _searchController.clear();
      _filterItems('');
    });
  }
}
