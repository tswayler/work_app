import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lottie/lottie.dart';
import 'package:go_router/go_router.dart'; // 👈 GoRouter

import '../auth/auth_state_notifier.dart';
import '../models/job_application.dart';
import '../presentation/widgets/job_description_app_bar.dart';
import '../presentation/widgets/job_match_card.dart';
import '../providers/applied_jobs_provider.dart';
import '../providers/job_provider.dart';
import 'apply_tab.dart';

class JobDescriptionScreen extends ConsumerStatefulWidget {
  final String jobId;
  final String jobTitle;
  final String companyName;
  final String location;
  final double salary; // numeric salary
  final List<String> highlights;
  final String jobDescription;
  final List<String> benefits;
  final List<String> requirements;
  final DateTime datePosted;
  final DateTime expirationDate;
  final String category;

  const JobDescriptionScreen({
    super.key,
    required this.jobId,
    required this.jobTitle,
    required this.companyName,
    required this.location,
    required this.salary,
    required this.highlights,
    required this.jobDescription,
    required this.benefits,
    required this.requirements,
    required this.datePosted,
    required this.expirationDate,
    required this.category,
  });

  @override
  ConsumerState<JobDescriptionScreen> createState() => _JobDescriptionScreenState();
}

class _JobDescriptionScreenState extends ConsumerState<JobDescriptionScreen> {
  bool isSaved = false;
  bool _isApplying = false;

  void _handleApply(BuildContext context, WidgetRef ref, String jobId) {
    debugPrint('[JobDetails] Apply tapped for jobId=${widget.jobId}');

    final alreadyApplied =
    ref.watch(appliedJobsProvider).any((app) => app.id == widget.jobId);

    if (alreadyApplied) {
      debugPrint('[JobDetails] Already applied — blocking');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("You have already applied for this job.")),
      );
      return;
    }

    final authStatus = ref.read(authStateProvider);
    debugPrint('[JobDetails] authStatus=$authStatus');
    if (authStatus == AuthStatus.guest) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please log in to apply for this job.")),
      );
      return;
    }

    setState(() => _isApplying = true);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Center(
        child: Lottie.asset(
          'assets/loaders/loader_1.json',
          width: 200,
          height: 200,
        ),
      ),
    );

    Future.delayed(const Duration(seconds: 2), () {
      Navigator.pop(context); // close loader

      // record application
      ref.read(appliedJobsProvider.notifier).addApplication(
        JobApplication(
          id: widget.jobId,
          title: widget.jobTitle,
          company: widget.companyName,
          status: 'Applied',
          appliedDate: DateTime.now(),
          location: widget.location,
          salary: widget.salary,
          highlights: widget.highlights,
        ),
      );

      setState(() => _isApplying = false);

      // ✅ GoRouter navigation (use your named route)
      debugPrint('[JobDetails] Navigating -> jobcenter-apply (${widget.jobId})');
      context.pushNamed(
        'jobcenter-apply',
        pathParameters: {'jobId': widget.jobId},
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Related jobs by category
    final jobState = ref.watch(jobProvider);
    final sameCategoryJobs = jobState.jobs[widget.category] ?? [];
    final relatedJobs =
    sameCategoryJobs.where((job) => job.id != widget.jobId).take(5).toList();

    return Scaffold(
      appBar: JobDescriptionAppBar(title: widget.jobTitle),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(
            widget.jobTitle,
            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          Text(
            widget.companyName,
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 16),

          Row(children: [
            const SizedBox(width: 8),
            Expanded(
              child: _InfoCard(title: 'Location', value: widget.location),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _InfoCard(
                title: 'Salary',
                value: '\$${widget.salary.toStringAsFixed(0)}',
              ),
            ),
          ]),

          const SizedBox(height: 16),
          const _SectionTitle('Job Highlights'),
          _ChipsList(widget.highlights),

          const SizedBox(height: 16),
          const _SectionTitle('Job Description'),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: _OutlinedCard(
              'Description',
              widget.jobDescription,
              showIcon: false,
            ),
          ),

          const SizedBox(height: 16),
          const _SectionTitle('Benefits'),
          _IconList(items: widget.benefits, icon: Icons.check_circle_outline),

          const SizedBox(height: 16),
          const _SectionTitle('Requirements'),
          _IconList(items: widget.requirements, icon: Icons.arrow_circle_right_outlined),

          const SizedBox(height: 16),
          const _SectionTitle('Job ID'),
          Text(
            widget.jobId,
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),

          const SizedBox(height: 16),
          _OutlinedCard(
            'Posted',
            widget.datePosted.toLocal().toString().split(' ').first,
          ),
          _OutlinedCard(
            'Expires',
            widget.expirationDate.toLocal().toString().split(' ').first,
          ),

          if (relatedJobs.isNotEmpty) ...[
            const SizedBox(height: 16),
            const _SectionTitle('You May Also Like'),
            SizedBox(
              height: 180,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: relatedJobs.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (_, i) => SizedBox(
                  width: 300,
                  child: JobMatchCard(
                    jobTitle: relatedJobs[i].title,
                    companyName: relatedJobs[i].companyName,
                    location: relatedJobs[i].location,
                    salary: relatedJobs[i].salary,
                  ),
                ),
              ),
            ),
          ],
        ]),
      ),
      bottomNavigationBar: ApplyTab(
        isSaved: isSaved,
        isApplying: _isApplying,
        jobId: widget.jobId,
        jobTitle: widget.jobTitle,
        companyName: widget.companyName,
        location: widget.location,
        category: widget.category,
        onSave: (newState) => setState(() => isSaved = newState),
        onApply: _handleApply,
      ),
    );
  }
}

/// Section title
class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Text(
        text,
        style: Theme.of(context)
            .textTheme
            .titleLarge
            ?.copyWith(fontWeight: FontWeight.bold),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title, value;
  const _InfoCard({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border.all(color: theme.colorScheme.outline),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.bodyMedium
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      ]),
    );
  }
}

class _OutlinedCard extends StatelessWidget {
  final String title, value;
  final bool showIcon;
  const _OutlinedCard(this.title, this.value, {this.showIcon = true});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.outline),
        color: theme.colorScheme.surface,
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (showIcon) Icon(Icons.info_outline, color: theme.colorScheme.primary),
        if (showIcon) const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
              title,
              style:
              Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
          ]),
        ),
      ]),
    );
  }
}

class _ChipsList extends StatelessWidget {
  final List<String> items;
  const _ChipsList(this.items);

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: items
          .map(
            (i) => Chip(
          label: Text(i),
          backgroundColor: primary.withOpacity(0.2),
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
        ),
      )
          .toList(),
    );
  }
}

class _IconList extends StatelessWidget {
  final List<String> items;
  final IconData icon;
  const _IconList({required this.items, required this.icon});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Column(
      children: items
          .map(
            (i) => Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Row(children: [
            Icon(icon, color: primary),
            const SizedBox(width: 10),
            Expanded(
              child: Text(i, style: Theme.of(context).textTheme.bodyLarge),
            ),
          ]),
        ),
      )
          .toList(),
    );
  }
}
