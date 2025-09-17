import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../presentation/widgets/skills_interests_add_button.dart';
import '../../providers/predefined_skills_provider.dart';
import '../../providers/skills_interests_provider.dart';
import '../../models/skills_interest.dart';

class SkillsInterestsScreen extends ConsumerWidget {
  const SkillsInterestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userSkills = ref.watch(skillsInterestsProvider);
    final predefinedSkillsMap = ref.watch(predefinedSkillsProvider);

    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        automaticallyImplyLeading: true,
        backgroundColor: cs.surface,
        elevation: 0,
        iconTheme: IconThemeData(color: cs.primary),
        title: Text(
          "Skills & Interests",
          style: text.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: cs.onSurface,
          ),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        children: [
          ...predefinedSkillsMap.entries.map((entry) {
            final category = entry.key;
            final skills = entry.value;

            // Sort: selected first
            final sortedSkills = [...skills];
            sortedSkills.sort((a, b) {
              final aSelected = userSkills.any((u) => u.title == a.title && u.isPredefined);
              final bSelected = userSkills.any((u) => u.title == b.title && u.isPredefined);
              return bSelected ? 1 : (aSelected ? -1 : 0);
            });

            return _SectionCard(
              title: category,
              children: [
                Wrap(
                  spacing: 10,
                  runSpacing: 12,
                  children: sortedSkills.map((skill) {
                    final isSelected = userSkills.any((u) => u.title == skill.title && u.isPredefined);

                    return _SkillChoiceChip(
                      label: skill.title,
                      selected: isSelected,
                      onSelected: (selected) {
                        if (selected) {
                          ref.read(skillsInterestsProvider.notifier).addSkillInterest(
                            SkillInterest(
                              title: skill.title,
                              icon: CupertinoIcons.star_fill,
                              isPredefined: true,
                            ),
                          );
                        } else {
                          ref.read(skillsInterestsProvider.notifier).removeSkillInterest(skill.title);
                        }
                      },
                    );
                  }).toList(),
                ),
              ],
            );
          }),

          if (userSkills.any((s) => !s.isPredefined)) ...[
            const SizedBox(height: 16),
            _SectionCard(
              title: "Your Skills",
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: userSkills
                      .where((s) => !s.isPredefined)
                      .map((skill) {
                    return InputChip(
                      label: Text(skill.title),
                      selected: true,
                      backgroundColor: cs.primary.withOpacity(0.15),
                      labelStyle: TextStyle(color: cs.primary, fontWeight: FontWeight.w600),
                      onDeleted: () {
                        ref.read(skillsInterestsProvider.notifier).removeSkillInterest(skill.title);
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ],
        ],
      ),
      floatingActionButton: SkillsInterestsAddButton(
        onPressed: () => _showAddSkillBottomSheet(context, ref),
      ),
    );
  }

  void _showAddSkillBottomSheet(BuildContext context, WidgetRef ref) {
    final TextEditingController skillController = TextEditingController();
    final cs = Theme.of(context).colorScheme;

    showModalBottomSheet(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: cs.outlineVariant,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Text(
                "Add a Skill or Interest",
                style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: skillController,
                decoration: InputDecoration(
                  hintText: "e.g. Design Thinking",
                  filled: true,
                  fillColor: cs.surfaceContainerHighest,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (skillController.text.trim().isNotEmpty) {
                      ref.read(skillsInterestsProvider.notifier).addSkillInterest(
                        SkillInterest(
                          title: skillController.text.trim(),
                          icon: CupertinoIcons.star_fill,
                        ),
                      );
                      Navigator.pop(ctx);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: cs.primary,
                    foregroundColor: cs.onPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text("Add Skill"),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Cupertino/HIG style choice chip
class _SkillChoiceChip extends StatelessWidget {
  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;

  const _SkillChoiceChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: onSelected,
      selectedColor: cs.primary.withOpacity(0.15),
      backgroundColor: cs.surfaceContainerHighest,
      checkmarkColor: cs.primary,
      labelStyle: text.bodyMedium?.copyWith(
        color: selected ? cs.primary : cs.onSurface,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(30),
        side: BorderSide(
          color: selected ? cs.primary : cs.outlineVariant,
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _SectionCard({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: text.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: cs.primary,
              )),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}
