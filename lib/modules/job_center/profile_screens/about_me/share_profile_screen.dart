import 'package:flutter/material.dart';

class ShareProfileScreen extends StatelessWidget {
  const ShareProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Work Experience"),
        backgroundColor: Colors.teal.shade800,
      ),
      body: const Center(
        child: Text(
          "This is the Work Experience Screen",
          style: TextStyle(fontSize: 18, color: Colors.black54),
        ),
      ),
    );
  }
}
