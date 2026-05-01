import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tea_garden_project/core/shared/helpers/app_styles.dart';

class DatePickerField extends StatefulWidget {
  final String? label;
  final DateTime? initialDate;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final ValueChanged<DateTime?> onDateSelected;
  final bool isRequired;
  final String? initialDateString; // NEW: For displaying pre-formatted dates

  const DatePickerField({
    super.key,
    this.label,
    required this.onDateSelected,
    this.initialDate,
    this.firstDate,
    this.lastDate,
    this.isRequired = true,
    this.initialDateString, // NEW: Accept pre-formatted date string
  });

  @override
  State<DatePickerField> createState() => _DatePickerFieldState();
}

class _DatePickerFieldState extends State<DatePickerField> {
  final TextEditingController _controller = TextEditingController();
  DateTime? selectedDate;

  @override
  void initState() {
    super.initState();
    _setInitialDate();
  }

  @override
  void didUpdateWidget(covariant DatePickerField oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Update if initial date changes
    if (widget.initialDate != oldWidget.initialDate ||
        widget.initialDateString != oldWidget.initialDateString) {
      _setInitialDate();
    }
  }

  void _setInitialDate() {
    // Priority 1: Use initialDate if provided
    if (widget.initialDate != null) {
      selectedDate = widget.initialDate;
      _controller.text = DateFormat('dd/MM/yyyy').format(widget.initialDate!);
    }
    // Priority 2: Use initialDateString if provided
    else if (widget.initialDateString != null &&
        widget.initialDateString!.isNotEmpty) {
      try {
        // Try to parse the date string
        selectedDate = DateFormat(
          'dd/MM/yyyy',
        ).parse(widget.initialDateString!);
        _controller.text = widget.initialDateString!;
      } catch (e) {
        // If parsing fails, keep empty
        selectedDate = null;
        _controller.text = '';
        debugPrint(
          "Failed to parse initial date string: ${widget.initialDateString}",
        );
      }
    }
    // Priority 3: Clear if nothing is provided
    else {
      selectedDate = null;
      _controller.text = '';
    }
  }

  void _setDate(DateTime? date) {
    selectedDate = date;
    _controller.text = date != null
        ? DateFormat('dd/MM/yyyy').format(date)
        : '';
  }

  Future<void> _pickDate() async {
    final initialDate = selectedDate ?? widget.initialDate ?? DateTime.now();
    final firstDate = widget.firstDate ?? DateTime(1900);
    final lastDate = widget.lastDate ?? DateTime(2100);

    final date = await showDatePicker(
      context: context,
      firstDate: firstDate,
      lastDate: lastDate,
      initialDate: initialDate.isBefore(firstDate)
          ? firstDate
          : initialDate.isAfter(lastDate)
          ? lastDate
          : initialDate,
    );

    if (date != null) {
      setState(() {
        _setDate(date);
      });
      widget.onDateSelected(date);
    }
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: _controller,
      readOnly: true,
      validator: (val) {
        if (widget.isRequired && (val == null || val.isEmpty)) {
          return "Required";
        }
        return null;
      },
      decoration: datePickerInputDecoration(widget.label ?? 'Select date'),
      onTap: _pickDate,
    );
  }
}

class NewDatePickerField extends StatelessWidget {
  final String label;
  final DateTime firstDate;
  final DateTime lastDate;
  final DateTime? selectedDate;
  final ValueChanged<DateTime?> onDateSelected;
  final String? hintText;
  final String? initialDateString; // NEW: For displaying pre-formatted dates

  const NewDatePickerField({
    super.key,
    required this.label,
    required this.firstDate,
    required this.lastDate,
    required this.onDateSelected,
    this.selectedDate,
    this.hintText,
    this.initialDateString, // NEW: Accept pre-formatted date string
  });

  DateTime _clamp(DateTime d, DateTime min, DateTime max) {
    if (d.isBefore(min)) return min;
    if (d.isAfter(max)) return max;
    return d;
  }

  @override
  Widget build(BuildContext context) {
    final textStyle = Theme.of(context).textTheme.bodyMedium!;
    final hintStyle = textStyle.copyWith(color: Colors.grey);

    // Determine what to display
    String displayText;
    if (selectedDate != null) {
      displayText = DateFormat('dd/MM/yyyy').format(selectedDate!);
    } else if (initialDateString != null && initialDateString!.isNotEmpty) {
      displayText = initialDateString!;
    } else {
      displayText = hintText ?? 'Select date';
    }

    // Determine text style
    final TextStyle displayStyle =
        (selectedDate != null ||
            (initialDateString != null && initialDateString!.isNotEmpty))
        ? textStyle
        : hintStyle;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 6),
        InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () async {
            // Use a safe initial date for the picker
            DateTime fallback = _clamp(DateTime.now(), firstDate, lastDate);
            DateTime initialForPicker;

            if (selectedDate != null) {
              initialForPicker = _clamp(selectedDate!, firstDate, lastDate);
            } else if (initialDateString != null &&
                initialDateString!.isNotEmpty) {
              try {
                DateTime parsedDate = DateFormat(
                  'dd/MM/yyyy',
                ).parse(initialDateString!);
                initialForPicker = _clamp(parsedDate, firstDate, lastDate);
              } catch (e) {
                initialForPicker = fallback;
              }
            } else {
              initialForPicker = fallback;
            }

            final picked = await showDatePicker(
              context: context,
              initialDate: initialForPicker,
              firstDate: firstDate,
              lastDate: lastDate,
            );
            if (picked != null) onDateSelected(picked);
          },
          child: InputDecorator(
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: Text(displayText, style: displayStyle)),
                const Icon(Icons.calendar_today),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
