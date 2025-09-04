// lib/modules/bmu/data/timesheet_data.dart
import '../models/timesheet_model.dart';

/// ✅ Mock timesheets for demo purposes
final List<Timesheet> mockTimesheets = [
  Timesheet(
    userId: 1,
    month: "August 2025",
    jobActivity: "Community Cleaning",
    daysAtPost: 20,
    daysAbsent: 2,
    excessDaysAtPost: 1,
    punctuality: "Excellent",
    attitude: "Good",
    supervisorRemarks: "Active participation and punctual",
    status: "Approved",
  ),
  Timesheet(
    userId: 2,
    month: "August 2025",
    jobActivity: "Road Maintenance",
    daysAtPost: 18,
    daysAbsent: 4,
    excessDaysAtPost: 0,
    punctuality: "Average",
    attitude: "Satisfactory",
    supervisorRemarks: "Needs to improve attendance",
    status: "Pending",
  ),
];
