import 'package:flutter/material.dart';

class WorkAbroadRecommendedJobsScreen extends StatelessWidget {
  const WorkAbroadRecommendedJobsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recommended Jobs'),
      ),
      body: const Center(
        child: Text('This is the Recommended Jobs screen'),
      ),
    );
  }
}
