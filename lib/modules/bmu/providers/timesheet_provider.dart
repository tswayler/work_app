// lib/modules/bmu/providers/timesheet_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/timesheet_data.dart';
import '../models/timesheet_model.dart';
import 'bmu_user_provider.dart';

/// ✅ Provider that returns the active user's timesheet data
final timesheetProvider = Provider<Timesheet?>((ref) {
  final user = ref.watch(bmuUserProvider);

  if (user == null) {
    print("⚠️ Cannot fetch timesheet → No user logged in");
    return null;
  }

  try {
    final sheet = mockTimesheets.firstWhere(
          (t) => t.userId == user.id,
    );
    print("📄 Timesheet found for ${user.name}: ${sheet.jobActivity}");
    return sheet;
  } catch (_) {
    print("⚠️ No timesheet found for ${user.name}");
    return null;
  }
});
