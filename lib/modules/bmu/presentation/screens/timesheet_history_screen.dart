import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:diagonal_decoration/diagonal_decoration.dart';

class TimesheetHistoryScreen extends StatefulWidget {
  const TimesheetHistoryScreen({super.key});

  @override
  State<TimesheetHistoryScreen> createState() => _TimesheetHistoryScreenState();
}

class _TimesheetHistoryScreenState extends State<TimesheetHistoryScreen> {
  final List<String> _months = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December'
  ];
  final List<String> _years = ['2023', '2024', '2025'];

  String? _selectedMonth;
  String? _selectedYear;

  final List<Map<String, String>> _timesheetData = [
    {
      'jobTitle': 'Field Officer',
      'month': 'January',
      'year': '2024',
      'daysAtPost': '20',
      'daysAbsent': '2',
      'punctuality': 'Good',
      'attitude': 'Excellent',
      'status': 'Approved'
    },
    {
      'jobTitle': 'Field Officer',
      'month': 'February',
      'year': '2024',
      'daysAtPost': '18',
      'daysAbsent': '4',
      'punctuality': 'Average',
      'attitude': 'Good',
      'status': 'Pending'
    },
    {
      'jobTitle': 'Field Officer',
      'month': 'March',
      'year': '2023',
      'daysAtPost': '22',
      'daysAbsent': '1',
      'punctuality': 'Excellent',
      'attitude': 'Excellent',
      'status': 'Approved'
    },
  ];

  List<Map<String, String>> _filteredTimesheetData = [];

  @override
  void initState() {
    super.initState();
    _filteredTimesheetData = _timesheetData;
  }

  void _filterData() {
    setState(() {
      _filteredTimesheetData = _timesheetData.where((item) {
        final matchesYear = _selectedYear == null || item['year'] == _selectedYear;
        final matchesMonth = _selectedMonth == null || item['month'] == _selectedMonth;
        return matchesYear && matchesMonth;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: theme.colorScheme.surface,
        elevation: 0,
        title: Text(
          'Timesheet History',
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      backgroundColor: theme.colorScheme.surface,
      body: Column(
        children: [
          _buildSearchBar(theme),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: _filteredTimesheetData.length,
              itemBuilder: (context, index) {
                return _buildTimesheetCard(context, _filteredTimesheetData[index], theme);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          Expanded(
            child: DropdownButtonFormField<String>(
              value: _selectedYear,
              hint: const Text('Select Year'),
              items: _years
                  .map((year) =>
                  DropdownMenuItem(value: year, child: Text(year)))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  _selectedYear = value;
                  _filterData();
                });
              },
              decoration: InputDecoration(
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10.0)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: DropdownButtonFormField<String>(
              value: _selectedMonth,
              hint: const Text('Select Month'),
              items: _months
                  .map((month) =>
                  DropdownMenuItem(value: month, child: Text(month)))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  _selectedMonth = value;
                  _filterData();
                });
              },
              decoration: InputDecoration(
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10.0)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimesheetCard(
      BuildContext context, Map<String, String> data, ThemeData theme) {
    final cs = theme.colorScheme;
    final isApproved = data['status']?.toLowerCase() == 'approved';
    final statusColor = isApproved ? Colors.green : Colors.orange;
    final statusIcon =
    isApproved ? Icons.check_circle : Icons.hourglass_empty;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10.0),
      decoration: DiagonalDecoration(
        lineColor: theme.dividerColor.withOpacity(0.2),
        backgroundColor: theme.cardColor,
        radius: const Radius.circular(20),
        lineWidth: 1.5,
        distanceBetweenLines: 8,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  cs.primary.withOpacity(0.05),
                  cs.surface,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: cs.outlineVariant.withOpacity(0.4)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// Job Title
                Text(
                  data['jobTitle'] ?? '',
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: cs.onSurface,
                  ),
                ),
                const SizedBox(height: 12),

                /// Details Grid
                _buildDetailRow('Month', data['month'] ?? '', cs),
                _buildDetailRow('Year', data['year'] ?? '', cs),
                _buildDetailRow('Days at Post', data['daysAtPost'] ?? '', cs),
                _buildDetailRow('Days Absent', data['daysAbsent'] ?? '', cs),
                _buildDetailRow('Punctuality', data['punctuality'] ?? '', cs),
                _buildDetailRow('Attitude', data['attitude'] ?? '', cs),

                const SizedBox(height: 14),

                /// Status Pill Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Status',
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: cs.onSurface,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.15),
                        border: Border.all(color: statusColor, width: 1.2),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Row(
                        children: [
                          Icon(statusIcon, color: statusColor, size: 18),
                          const SizedBox(width: 6),
                          Text(
                            data['status'] ?? '',
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: statusColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, ColorScheme cs) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: cs.onSurfaceVariant,
            ),
          ),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: cs.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
