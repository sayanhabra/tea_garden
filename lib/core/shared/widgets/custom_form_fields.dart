// lib/core/shared/widgets/custom_form_fields.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tea_garden_project/core/shared/helpers/app_colors.dart';

class BuildTextField extends StatefulWidget {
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
    this.contentPadding = const EdgeInsets.symmetric(
      horizontal: 16,
      vertical: 14,
    ),
    this.isRequired = false,
  });

  @override
  State<BuildTextField> createState() => _BuildTextFieldState();
}

class _BuildTextFieldState extends State<BuildTextField> {
  late TextEditingController _controller;
  late String _errorText;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
    _errorText = widget.errorText ?? '';

    // Add listener to handle external error text changes
    _controller.addListener(_onTextChanged);
  }

  @override
  void didUpdateWidget(BuildTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.errorText != widget.errorText) {
      setState(() {
        _errorText = widget.errorText ?? '';
      });
    }
    if (oldWidget.initialValue != widget.initialValue &&
        widget.initialValue != _controller.text) {
      _controller.text = widget.initialValue ?? '';
    }
  }

  void _onTextChanged() {
    widget.onChanged(_controller.text);
    if (_errorText.isNotEmpty) {
      setState(() {
        _errorText = '';
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Color _getBorderColor(Set<MaterialState> states) {
  //   if (_errorText.isNotEmpty) {
  //     return widget.errorBorderColor ?? Colors.red;
  //   }
  //   if (states.contains(MaterialState.focused)) {
  //     return widget.focusedBorderColor ?? AppColors.primaryGreen;
  //   }
  //   return widget.borderColor ?? Colors.grey[300]!;
  // }

  @override
  Widget build(BuildContext context) {
    // final theme = Theme.of(context);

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
        TextFormField(
          controller: _controller,
          focusNode: widget.focusNode,
          obscureText: widget.obscureText,
          readOnly: widget.readOnly,
          enabled: widget.enabled,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          maxLines: widget.maxLines,
          minLines: widget.minLines,
          maxLength: widget.maxLength,
          textCapitalization: widget.textCapitalization,
          inputFormatters: widget.inputFormatters,
          onTap: widget.onTap,
          onFieldSubmitted: widget.onSubmitted,
          validator: (value) {
            if (widget.validator != null) {
              return widget.validator!(value);
            }
            if (widget.isRequired && (value == null || value.trim().isEmpty)) {
              return '${widget.label} is required';
            }
            return null;
          },
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
            errorText: _errorText.isNotEmpty ? _errorText : null,
            counterText: widget.showCounter ? null : '',
            filled: widget.fillColor != null,
            fillColor: widget.fillColor,
            suffixIcon: widget.suffixIcon,
            prefixIcon: widget.prefixIcon,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              borderSide: BorderSide(
                color: widget.borderColor ?? Colors.grey[300]!,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              borderSide: BorderSide(
                color: widget.borderColor ?? Colors.grey[300]!,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              borderSide: BorderSide(
                color: widget.focusedBorderColor ?? AppColors.primaryGreen,
                width: 2,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              borderSide: BorderSide(
                color: widget.errorBorderColor ?? Colors.red,
              ),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              borderSide: BorderSide(
                color: widget.errorBorderColor ?? Colors.red,
                width: 2,
              ),
            ),
            contentPadding: widget.contentPadding,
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
