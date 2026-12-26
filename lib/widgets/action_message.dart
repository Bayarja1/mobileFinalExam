import 'package:flutter/material.dart';

import '../core/app_exception.dart';

Future<bool> runWithMessage(
  BuildContext context,
  Future<void> Function() action, {
  String? success,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  String? message = success;
  var ok = true;
  try {
    await action();
  } on AppException catch (e) {
    ok = false;
    message = e.message;
  } on Exception {
    ok = false;
    message = 'Алдаа гарлаа. Дахин оролдоно уу';
  }
  if (message != null) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
  return ok;
}
