import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../presentation/widgets/job_card.dart';
import '../providers/saved_jobs_provider.dart';

class SavedJobsScreen extends ConsumerWidget {
  const SavedJobsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final savedJobs = ref.watch(savedJobsProvider); // Watch saved jobs state
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface, // Use background color from the theme
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(120),
        child: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: Colors.teal.shade800, // Keep the AppBar as it is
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
                  "Saved Jobs",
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
        padding: const EdgeInsets.all(16.0),
        child: savedJobs.isEmpty
            ? Center(
          child: Text(
            "No saved jobs yet!",
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurface.withOpacity(0.6), // Empty state text color
            ),
          ),
        )
            : ListView.builder(
          itemCount: savedJobs.length,
          itemBuilder: (context, index) {
            final job = savedJobs[index];

            return Column(
              children: [
                JobCard(
                  jobId: job.id, // Pass jobId here
                  jobTitle: job.title,
                  companyName: job.companyName,
                  location: job.location,
                  salary: job.salary, // if job.salary is a double
                  highlights: job.highlights,
                  jobDescription: job.jobDescription,
                  datePosted: job.datePosted,
                  expirationDate: job.expirationDate,
                  isSaved: true, // Since it's a saved job, set isSaved to true
                  onSave: () {
                    ref.read(savedJobsProvider.notifier).toggleJob(job); // Toggle saved state
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("${job.title} removed from saved jobs"),
                      ),
                    );
                  },
                  benefits: job.benefits ?? [],
                  requirements: job.requirements ?? [],
                  onTap: () {}, // Pass an empty function for onTap
                ),
                const SizedBox(height: 16),
              ],
            );
          },
        ),
      ),
    );
  }
}
