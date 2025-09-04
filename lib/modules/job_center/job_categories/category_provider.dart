import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

// Category model
class JobCategory {
  final String name;
  final dynamic icon;

  JobCategory({required this.name, required this.icon});
}

// Category list provider
final categoryProvider = Provider<List<JobCategory>>((ref) {
  return [
    JobCategory(name: 'Tech', icon: LucideIcons.code),
    JobCategory(name: 'Finance', icon: LucideIcons.dollarSign),
    JobCategory(name: 'Marketing', icon: LucideIcons.megaphone),
    JobCategory(name: 'Health', icon: LucideIcons.heartPulse),
    JobCategory(name: 'Education', icon: LucideIcons.bookOpen),
    JobCategory(name: 'Construction', icon: LucideIcons.hardHat),
    JobCategory(name: 'Sales', icon: LucideIcons.shoppingCart),
    JobCategory(name: 'Customer Service', icon: LucideIcons.headphones),
    JobCategory(name: 'Design', icon: LucideIcons.palette),
    JobCategory(name: 'Engineering', icon: LucideIcons.wrench),
    JobCategory(name: 'Legal', icon: LucideIcons.scale),
    JobCategory(name: 'Hospitality', icon: LucideIcons.bed),
    JobCategory(name: 'Retail', icon: LucideIcons.shoppingBag),
    JobCategory(name: 'Transport', icon: LucideIcons.truck),
    JobCategory(name: 'Real Estate', icon: LucideIcons.house),
    JobCategory(name: 'Human Resources', icon: LucideIcons.users),
    JobCategory(name: 'Data Science', icon: LucideIcons.database),
    JobCategory(name: 'Freelance', icon: LucideIcons.briefcase),
    JobCategory(name: 'Agriculture', icon: LucideIcons.leaf),
    JobCategory(name: 'Government', icon: LucideIcons.building),
  ];
});

// Search query state provider
final searchQueryProvider = StateProvider<String>((ref) => '');
