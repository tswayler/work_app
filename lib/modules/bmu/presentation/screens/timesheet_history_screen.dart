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
    {'jobTitle': 'Field Officer', 'month': 'January', 'year': '2024', 'daysAtPost': '20', 'daysAbsent': '2', 'punctuality': 'Good', 'attitude': 'Excellent', 'status': 'Approved'},
    {'jobTitle': 'Field Officer', 'month': 'February', 'year': '2024', 'daysAtPost': '18', 'daysAbsent': '4', 'punctuality': 'Average', 'attitude': 'Good', 'status': 'Pending'},
    {'jobTitle': 'Field Officer', 'month': 'March', 'year': '2023', 'daysAtPost': '22', 'daysAbsent': '1', 'punctuality': 'Excellent', 'attitude': 'Excellent', 'status': 'Approved'},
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
    final isDark = theme.brightness == Brightness.dark;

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
              items: _years.map((year) => DropdownMenuItem(value: year, child: Text(year))).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedYear = value;
                  _filterData();
                });
              },
              decoration: InputDecoration(
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: DropdownButtonFormField<String>(
              value: _selectedMonth,
              hint: const Text('Select Month'),
              items: _months.map((month) => DropdownMenuItem(value: month, child: Text(month))).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedMonth = value;
                  _filterData();
                });
              },
              decoration: InputDecoration(
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimesheetCard(BuildContext context, Map<String, String> data, ThemeData theme) {
    final textColorPrimary = theme.textTheme.bodyLarge?.color ?? Colors.black;
    final textColorSecondary = theme.textTheme.bodyMedium?.color?.withOpacity(0.7) ?? Colors.grey;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10.0),
      decoration: DiagonalDecoration(
        lineColor: theme.dividerColor.withOpacity(0.2),
        backgroundColor: theme.cardColor,
        radius: const Radius.circular(20),
        lineWidth: 1.5,
        distanceBetweenLines: 8,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              data['jobTitle'] ?? '',
              style: GoogleFonts.roboto(
                fontSize: MediaQuery.of(context).size.width * 0.045,
                fontWeight: FontWeight.bold,
                color: textColorPrimary,
              ),
            ),
            const SizedBox(height: 10),
            _buildDetailRow('Month:', data['month'] ?? '', textColorSecondary, textColorPrimary),
            _buildDetailRow('Year:', data['year'] ?? '', textColorSecondary, textColorPrimary),
            _buildDetailRow('Days at Post:', data['daysAtPost'] ?? '', textColorSecondary, textColorPrimary),
            _buildDetailRow('Days Absent:', data['daysAbsent'] ?? '', textColorSecondary, textColorPrimary),
            _buildDetailRow('Punctuality:', data['punctuality'] ?? '', textColorSecondary, textColorPrimary),
            _buildDetailRow('Attitude:', data['attitude'] ?? '', textColorSecondary, textColorPrimary),
            const SizedBox(height: 10),
            _buildStatusRow(context, data['status'] ?? '', theme),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, Color labelColor, Color valueColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.roboto(fontSize: 16, fontWeight: FontWeight.w500, color: labelColor),
        ),
        Text(
          value,
          style: GoogleFonts.roboto(fontSize: 16, fontWeight: FontWeight.bold, color: valueColor),
        ),
      ],
    );
  }

  Widget _buildStatusRow(BuildContext context, String status, ThemeData theme) {
    final bool isApproved = status.toLowerCase() == 'approved';
    final Color statusColor = isApproved ? Colors.green : Colors.orange;
    final IconData statusIcon = isApproved ? Icons.check_circle : Icons.hourglass_empty;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Status:',
          style: GoogleFonts.roboto(fontSize: 16, fontWeight: FontWeight.bold, color: theme.textTheme.bodyLarge?.color),
        ),
        Row(
          children: [
            Icon(statusIcon, color: statusColor),
            const SizedBox(width: 8),
            Text(
              status,
              style: GoogleFonts.roboto(fontSize: 16, fontWeight: FontWeight.bold, color: statusColor),
            ),
          ],
        ),
      ],
    );
  }
}
