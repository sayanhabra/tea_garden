import 'package:flutter/material.dart';

class Failure {
  String? error;
  String? message;
  Failure({required this.error, this.message});
}

class AppPopup {
  static void show(BuildContext context) => ScaffoldMessenger.of(context)
      .showSnackBar(const SnackBar(content: Text("data")));
  static void removeAll(BuildContext context) {
    ScaffoldMessenger.of(context).clearSnackBars();
  }
}

class OfflineException extends Failure {
  OfflineException({required super.error, super.message});
}
