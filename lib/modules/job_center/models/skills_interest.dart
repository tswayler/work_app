import 'package:flutter/material.dart';

class SkillInterest {
  final String title;
  final IconData icon;
  final bool isPredefined;

  SkillInterest({
    required this.title,
    required this.icon,
    this.isPredefined = false,
  });
}
