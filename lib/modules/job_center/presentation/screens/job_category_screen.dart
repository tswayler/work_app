import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:toastification/toastification.dart';
import 'package:lottie/lottie.dart';
import '../../job_description/job_description_screen.dart';
import '../../providers/job_provider.dart';
import '../../providers/saved_jobs_provider.dart';
import '../../providers/selected_job_provider.dart';
import '../widgets/filter_bottom_sheet.dart';
import '../widgets/job_card.dart';
import '../widgets/shimmer_job_card.dart';


class JobCategoryScreen extends ConsumerStatefulWidget {
  final String categoryName;

  const JobCategoryScreen({super.key, required this.categoryName});

  @override
  _JobCategoryScreenState createState() => _JobCategoryScreenState();
}

class _JobCategoryScreenState extends ConsumerState<JobCategoryScreen> {
  String searchQuery = "";

  @override
  Widget build(BuildContext context) {
    final jobState = ref.watch(jobProvider); // Fixed
    final savedJobs = ref.watch(savedJobsProvider);
    final jobList = jobState.jobs[widget.categoryName] ?? []; // Fixed
    final filteredJobs = jobList
        .where((job) => job.title.toLowerCase().contains(searchQuery.toLowerCase()))
        .toList();

    final isLoading = jobState.isLoading; // Fixed

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(170),
        child: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: Colors.teal.shade800,
          elevation: 0,
          flexibleSpace: Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, top: 50),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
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
                const SizedBox(height: 8),
                Text(
                  widget.categoryName,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Cocogoose',
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  onChanged: (query) {
                    setState(() => searchQuery = query);
                  },
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Search jobs...',
                    hintStyle: const TextStyle(color: Colors.white70),
                    prefixIcon: const Icon(Icons.search, color: Colors.white70),
                    suffixIcon: IconButton(
                      icon: const Icon(LucideIcons.slidersHorizontal, color: Colors.white70),
                      onPressed: () {
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                          ),
                          builder: (context) {
                            return FilterBottomSheet(
                              onApply: (filters) {
                                print(filters);
                              },
                              scrollController: ScrollController(),
                            );
                          },
                        );
                      },
                    ),
                    filled: true,
                    fillColor: Colors.black.withOpacity(0.3),
                    contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: isLoading
            ? ListView.builder(
          itemCount: 5,
          itemBuilder: (context, index) => const ShimmerJobCard(),
        )
            : filteredJobs.isEmpty
            ? Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                height: 110,
                child: Lottie.asset('assets/animations/not_found.json'),
              ),
              const SizedBox(height: 12),
              const Text(
                "No jobs found",
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        )
            : ListView.builder(
          itemCount: filteredJobs.length,
          itemBuilder: (context, index) {
            final job = filteredJobs[index];
            return JobCard(
              jobId: job.id,
              jobTitle: job.title,
              companyName: job.companyName,
              location: job.location,
              salary: job.salary,
              highlights: job.highlights,
              jobDescription: job.jobDescription,
              benefits: job.benefits,
              requirements: job.requirements,
              datePosted: job.datePosted,
              expirationDate: job.expirationDate,
              isSaved: savedJobs.contains(job),
              onSave: () {
                ref.read(savedJobsProvider.notifier).toggleJob(job);
                final message = savedJobs.contains(job)
                    ? "${job.title} removed from saved jobs"
                    : "${job.title} saved";
                toastification.show(
                  context: context,
                  description: Text(message),
                  icon: const Icon(Icons.info, color: Colors.grey),
                  type: ToastificationType.info,
                  style: ToastificationStyle.flat,
                  alignment: Alignment.topCenter,
                  autoCloseDuration: const Duration(seconds: 3),
                );
              },
              onTap: () {
                ref.read(selectedJobProvider.notifier).state = job.id;
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => JobDescriptionScreen(
                      jobId: job.id,
                      jobTitle: job.title,
                      companyName: job.companyName,
                      location: job.location,
                      salary: job.salary,
                      highlights: job.highlights,
                      jobDescription: job.jobDescription,
                      benefits: job.benefits,
                      requirements: job.requirements,
                      datePosted: job.datePosted,
                      expirationDate: job.expirationDate,
                      category: job.category ?? 'Unknown',
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
