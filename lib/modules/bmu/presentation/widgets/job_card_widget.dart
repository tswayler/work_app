import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

class JobCardWidget extends StatelessWidget {
  final int index;

  const JobCardWidget({super.key, required this.index});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> cardInfo = [
      {'icon': LucideIcons.clipboardList, 'text': 'Timesheet'},
      {'icon': LucideIcons.mail, 'text': 'Engagement Letter'},
      {'icon': LucideIcons.checkSquare, 'text': 'Shortlist Letter'},
      {'icon': LucideIcons.checkSquare, 'text': 'Validation Slip'},
      {'icon': LucideIcons.fileText, 'text': 'View PDF'},
    ];

    return GestureDetector(
      onTap: () {
        // Handle the tap action based on the card text
        final cardText = cardInfo[index]['text'];
        if (cardText == 'Timesheet') {
          // Logic for Timesheet
          print('Timesheet tapped!');
        } else if (cardText == 'View PDF') {
          // Logic for PDF view
          print('View PDF tapped!');
        }
      },
      child: Container(
        width: MediaQuery.of(context).size.width / 2 - 16,
        height: 90,
        decoration: BoxDecoration(
          color: const Color(0xFFFDF5E6),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.shade300, width: 1),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: const Color(0xFFFFF8AF),
                child: Icon(cardInfo[index]['icon'], color: const Color(0xFFEF3340)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  cardInfo[index]['text'],
                  style: const TextStyle(fontSize: 16, color: Colors.black),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
