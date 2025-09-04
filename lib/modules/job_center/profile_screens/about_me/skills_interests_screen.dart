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

    return Scaffold(
      backgroundColor: Colors.white,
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
                Container(
                  height: 46,
                  width: 46,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.black.withOpacity(0.1),
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Skills & Interests",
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Skills & Interests",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.teal,
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView(
                children: [
                  ...predefinedSkillsMap.entries.map((entry) {
                    final category = entry.key;
                    final skills = entry.value;

                    final sortedSkills = [...skills];
                    sortedSkills.sort((a, b) {
                      final aSelected = userSkills.any((userSkill) =>
                      userSkill.title == a.title &&
                          userSkill.isPredefined);
                      final bSelected = userSkills.any((userSkill) =>
                      userSkill.title == b.title &&
                          userSkill.isPredefined);
                      return bSelected ? 1 : (aSelected ? -1 : 0);
                    });

                    return Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.teal.shade200),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      margin: const EdgeInsets.symmetric(vertical: 8.0),
                      child: ExpansionTile(
                        title: Text(
                          category,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.teal.shade800,
                          ),
                        ),
                        childrenPadding: const EdgeInsets.all(8.0),
                        children: [
                          Wrap(
                            spacing: 8.0,
                            runSpacing: 4.0,
                            children: sortedSkills.map((skill) {
                              final isSelected = userSkills.any((userSkill) =>
                              userSkill.title == skill.title &&
                                  userSkill.isPredefined);

                              return ChoiceChip(
                                label: Text(skill.title),
                                selected: isSelected,
                                backgroundColor: Colors.teal.shade100,
                                selectedColor: Colors.teal.shade700,
                                labelStyle: TextStyle(
                                  color: isSelected
                                      ? Colors.white
                                      : Colors.teal.shade800,
                                ),
                                padding: const EdgeInsets.symmetric(
                                    vertical: 4, horizontal: 8),
                                onSelected: (selected) {
                                  if (selected) {
                                    ref
                                        .read(skillsInterestsProvider.notifier)
                                        .addSkillInterest(
                                      SkillInterest(
                                        title: skill.title,
                                        icon: Icons.star,
                                        isPredefined: true,
                                      ),
                                    );
                                  } else {
                                    ref
                                        .read(skillsInterestsProvider.notifier)
                                        .removeSkillInterest(skill.title);
                                  }
                                },
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    );
                  }),

                  if (userSkills.isNotEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8.0),
                      child: Text(
                        'User Added Skills',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                  Wrap(
                    spacing: 8.0,
                    runSpacing: 4.0,
                    children: userSkills
                        .where((skill) => !skill.isPredefined)
                        .map((skill) {
                      return ChoiceChip(
                        label: Text(skill.title),
                        selected: true,
                        backgroundColor: Colors.teal.shade100,
                        selectedColor: Colors.teal.shade700,
                        labelStyle: const TextStyle(color: Colors.white),
                        onSelected: (_) {
                          ref
                              .read(skillsInterestsProvider.notifier)
                              .removeSkillInterest(skill.title);
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: SkillsInterestsAddButton(
        onPressed: () => _showAddSkillBottomSheet(context, ref),
      ),
    );
  }

  void _showAddSkillBottomSheet(BuildContext context, WidgetRef ref) {
    final TextEditingController skillController = TextEditingController();
    final IconData selectedIcon = Icons.star;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Add a Skill or Interest",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: skillController,
                decoration: InputDecoration(
                  hintText: "Enter skill or interest",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                      vertical: 12, horizontal: 10),
                ),
              ),
              const SizedBox(height: 12),
              SkillsInterestsAddButton(
                onPressed: () {
                  if (skillController.text.trim().isNotEmpty) {
                    ref.read(skillsInterestsProvider.notifier).addSkillInterest(
                      SkillInterest(
                        title: skillController.text.trim(),
                        icon: selectedIcon,
                      ),
                    );
                    Navigator.pop(context);
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
