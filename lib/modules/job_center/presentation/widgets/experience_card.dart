import 'package:flutter/material.dart';

class ExperienceCard extends StatelessWidget {
  final String companyName;
  final String position;
  final String startDate;
  final String endDate;
  final String location;
  final List<String> responsibilities;

  const ExperienceCard({
    super.key,
    required this.companyName,
    required this.position,
    required this.startDate,
    required this.endDate,
    required this.location,
    required this.responsibilities,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              companyName,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              position,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              "$startDate - $endDate",
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 8),
            Text(
              "Location: $location",
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 8),
            Text(
              "Responsibilities:",
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            ...responsibilities.map((responsibility) {
              return Padding(
                padding: const EdgeInsets.only(left: 16.0),
                child: Text("• $responsibility"),
              );
            }),
          ],
        ),
      ),
    );
  }
}
