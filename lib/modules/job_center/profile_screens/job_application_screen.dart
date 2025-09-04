import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../presentation/widgets/application_details_sheet.dart';
import '../presentation/widgets/job_application_card.dart';
import '../presentation/widgets/show_application_details.dart';
import '../providers/job_application_provider.dart';

class JobApplicationsScreen extends ConsumerWidget {
  const JobApplicationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final applications = ref.watch(jobApplicationProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(120),
        child: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: Colors.teal.shade800,
          elevation: 0,
          flexibleSpace: Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, top: 50),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      height: 46,
                      width: 46,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.black.withOpacity(0.1),
                      ),
                      child: IconButton(
                        icon: const Icon(LucideIcons.arrowLeft, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text(
                  "My Applications",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Cocogoose',
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: applications.isEmpty
            ? Center(
          child: Text(
            "You haven’t applied to any jobs yet.",
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
        )
            : ListView.builder(
          itemCount: applications.length,
          itemBuilder: (context, index) {
            final app = applications[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: JobApplicationCard(
                jobTitle: app.title,
                companyName: app.company,
                location: app.location,
                applicationStatus: app.status,
                applicationDate: app.appliedDate,
                jobHighlights: app.highlights,
                salary: app.salary,
                onTap: () => showApplicationDetails(context, app),
              ),
            );
          },
        ),
      ),
    );
  }
}
