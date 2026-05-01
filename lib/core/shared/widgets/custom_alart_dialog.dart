import 'package:flutter/material.dart';

class CustomAlertDialog extends StatelessWidget {
  final String title;
  final Widget subtitle;
  final VoidCallback onYes;
  final VoidCallback onNo;

  const CustomAlertDialog({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onYes,
    required this.onNo,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
      ),
      content: subtitle,
      actions: [
        TextButton(
          onPressed: onNo,
          child: const Text("No", style: TextStyle(color: Colors.red)),
        ),
        ElevatedButton(
          onPressed: onYes,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: const Text("Yes"),
        ),
      ],
    );
  }
}

class SingleButtonDialog extends StatelessWidget {
  final String title;
  final Widget subtitle;
  final VoidCallback onOk;

  const SingleButtonDialog({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onOk,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
      ),
      content: subtitle,
      actions: [
        Center(
          child: ElevatedButton(
            onPressed: onOk,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text("OK", style: TextStyle(color: Colors.white)),
          ),
        ),
      ],
    );
  }
}
