import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:intl/intl.dart';
import 'package:custom_date_range_picker/custom_date_range_picker.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../widgets/payment_card.dart'; // Assuming you moved the card out here

class PaymentHistoryScreen extends StatefulWidget {
  const PaymentHistoryScreen({super.key});

  @override
  State<PaymentHistoryScreen> createState() => _PaymentHistoryScreenState();
}

class _PaymentHistoryScreenState extends State<PaymentHistoryScreen> {
  DateTime? _startDate;
  DateTime? _endDate;
  final DateFormat _dateFormatter = DateFormat('MMM dd, yyyy');

  final List<Map<String, dynamic>> _allPayments = [
    {
      'date': DateTime(2024, 11, 24),
      'title': 'Cash Received',
      'amount': '100.00',
      'details': ['21 Days', 'No Deductions'],
    },
    {
      'date': DateTime(2024, 10, 22),
      'title': 'Cash Received',
      'amount': '200.00',
      'details': ['Part-time', 'Deductions Applied'],
    },
    {
      'date': DateTime(2024, 9, 18),
      'title': 'Bonus Payment',
      'amount': '150.00',
      'details': ['15 Days', 'No Deductions'],
    },
    {
      'date': DateTime(2024, 10, 5),
      'title': 'Overtime Payment',
      'amount': '250.00',
      'details': ['Overtime', 'No Deductions'],
    },
    {
      'date': DateTime(2024, 8, 15),
      'title': 'Project Bonus',
      'amount': '300.00',
      'details': ['Special Project', 'No Deductions'],
    },
    {
      'date': DateTime(2024, 7, 20),
      'title': 'Annual Bonus',
      'amount': '500.00',
      'details': ['Annual Bonus', 'No Deductions'],
    },
  ];

  List<Map<String, dynamic>> _filteredPayments = [];

  @override
  void initState() {
    super.initState();
    _filteredPayments = _allPayments;
  }

  void _filterPayments() {
    if (_startDate != null && _endDate != null) {
      setState(() {
        _filteredPayments = _allPayments.where((payment) {
          return payment['date'].isAfter(_startDate!.subtract(const Duration(days: 1))) &&
              payment['date'].isBefore(_endDate!.add(const Duration(days: 1)));
        }).toList();
      });
    } else {
      setState(() {
        _filteredPayments = _allPayments;
      });
    }
  }

  void _showDatePicker(BuildContext context) {
    showCustomDateRangePicker(
      context,
      dismissible: true,
      minimumDate: DateTime(2023, 1, 1),
      maximumDate: DateTime(2024, 12, 31),
      endDate: _endDate,
      startDate: _startDate,
      onApplyClick: (start, end) {
        setState(() {
          _startDate = start;
          _endDate = end;
          _filterPayments();
        });
      },
      onCancelClick: () {
        setState(() {
          _startDate = null;
          _endDate = null;
          _filteredPayments = _allPayments;
        });
      },
      backgroundColor: Theme.of(context).colorScheme.surface,
      primaryColor: Theme.of(context).colorScheme.primary,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: color.surface,
        title: Text('Payment History', style: TextStyle(color: color.onSurface)),
        centerTitle: true,
        iconTheme: IconThemeData(color: color.onSurface),
      ),
      body: Container(
        color: color.surface,
        child: Column(
          children: [
            if (_startDate != null && _endDate != null)
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    Icon(LucideIcons.calendar, color: color.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Payments from ${_dateFormatter.format(_startDate!)} to ${_dateFormatter.format(_endDate!)}',
                        style: GoogleFonts.roboto(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: color.primary,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.clear, color: color.primary),
                      onPressed: () {
                        setState(() {
                          _startDate = null;
                          _endDate = null;
                          _filteredPayments = _allPayments;
                        });
                      },
                    ),
                  ],
                ),
              ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16.0),
                itemCount: _filteredPayments.length,
                itemBuilder: (context, index) {
                  final payment = _filteredPayments[index];
                  return PaymentCard(
                    date: payment['date'],
                    title: payment['title'],
                    amount: payment['amount'],
                    details: payment['details'],
                  )
                      .animate()
                      .fadeIn(duration: 300.ms)
                      .slide(begin: const Offset(0, 0.2), duration: 300.ms)
                      .scale(delay: 100.ms);
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: color.primary,
        onPressed: () => _showDatePicker(context),
        child: const Icon(Icons.date_range, color: Colors.white),
      ),
    );
  }
}
