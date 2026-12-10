import 'package:flutter/foundation.dart';

enum AppRole { student, teacher, admin }

AppRole? roleFromString(String? s) {
  for (final r in AppRole.values) {
    if (r.name == s) return r;
  }
  return null;
}

String roleLabel(AppRole r) => switch (r) {
      AppRole.student => 'Student',
      AppRole.teacher => 'Teacher',
      AppRole.admin => 'Admin',
    };

/// Role the user picked on the login screen (checked once after login).
final ValueNotifier<AppRole?> expectedRole = ValueNotifier<AppRole?>(null);

/// Message shown on the login screen after a failed role check.
final ValueNotifier<String?> loginError = ValueNotifier<String?>(null);
