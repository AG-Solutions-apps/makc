import 'package:flutter/material.dart';
import 'package:makc/Screens/new_dashboard_page.dart';

class RoleRouter {
  static const int newAppUserType = 5;

  /// Extracts `user_type` (or `userType`) from `/login` or `/fetch-profile` payloads.
  static int? extractUserType(dynamic payload) {
    if (payload == null) return null;
    if (payload is Map) {
      if (payload.containsKey('user_type')) {
        final parsed = _parseInt(payload['user_type']);
        if (parsed != null) return parsed;
      }
      if (payload.containsKey('userType')) {
        final parsed = _parseInt(payload['userType']);
        if (parsed != null) return parsed;
      }
      for (final key in const ['raw', 'data', 'UserInfo', 'user']) {
        if (payload.containsKey(key)) {
          final found = extractUserType(payload[key]);
          if (found != null) return found;
        }
      }
    } else if (payload is List) {
      for (final item in payload) {
        final found = extractUserType(item);
        if (found != null) return found;
      }
    }
    return null;
  }

  static Widget? screenForUserType(int? userType) {
    if (userType == newAppUserType) {
      return const NewDashboardPage();
    }
    return null;
  }

  static int? _parseInt(dynamic val) {
    if (val == null) return null;
    if (val is int) return val;
    if (val is num) return val.toInt();
    return int.tryParse(val.toString().trim());
  }
}
