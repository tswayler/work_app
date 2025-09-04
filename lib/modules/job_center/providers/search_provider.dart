import 'package:flutter_riverpod/flutter_riverpod.dart';

// Holds the current search query
final searchQueryProvider = StateProvider<String>((ref) => "");

// Simulated job list provider (replace with actual job fetching logic)
final jobListProvider = Provider<List<Map<String, String>>>((ref) => [
  {
    'jobTitle': 'Backend Developer',
    'companyName': 'Tech Corp',
    'location': 'San Francisco, CA',
    'salaryRange': '\$80,000 - \$100,000'
  },
  {
    'jobTitle': 'Graphic Designer',
    'companyName': 'Design Studio',
    'location': 'New York, NY',
    'salaryRange': '\$50,000 - \$70,000'
  },
  {
    'jobTitle': 'Operations Manager',
    'companyName': 'Logistics LLC',
    'location': 'Seattle, WA',
    'salaryRange': '\$70,000 - \$90,000'
  },
]);

// Filters job listings based on search query
final filteredJobsProvider = Provider<List<Map<String, String>>>((ref) {
  final query = ref.watch(searchQueryProvider);
  final allJobs = ref.watch(jobListProvider);

  if (query.isEmpty) return allJobs;

  return allJobs
      .where((job) =>
  job['jobTitle']!.toLowerCase().contains(query.toLowerCase()) ||
      job['companyName']!.toLowerCase().contains(query.toLowerCase()))
      .toList();
});
