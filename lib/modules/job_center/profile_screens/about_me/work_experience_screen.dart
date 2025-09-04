import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class WorkExperienceScreen extends StatefulWidget {
  const WorkExperienceScreen({super.key, required Map experienceData});

  @override
  _WorkExperienceScreenState createState() => _WorkExperienceScreenState();
}

class _WorkExperienceScreenState extends State<WorkExperienceScreen> {
  final TextEditingController jobTitleController = TextEditingController();
  final TextEditingController companyController = TextEditingController();
  final TextEditingController locationController = TextEditingController();
  final TextEditingController responsibilitiesController = TextEditingController();

  DateTime? startDate;
  DateTime? endDate;
  bool isCurrentlyWorking = false;

  String employmentType = 'Full-time'; // Default selection

  final List<String> employmentTypes = [
    'Full-time',
    'Part-time',
    'Contract',
    'Internship',
    'Freelance',
  ];

  Future<void> _selectDate(BuildContext context, {required bool isStartDate}) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2020, 1, 1),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        if (isStartDate) {
          startDate = picked;
        } else {
          endDate = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(120),
        child: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: Colors.white,
          elevation: 0,
          flexibleSpace: Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, top: 50),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Back Button
                Container(
                  height: 50,
                  width: 50,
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
                // Screen Title
                const Text(
                  "Work Experience",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Cocogoose',
                    color: Colors.teal,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Add your work experience",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'CreatoDisplay',
                ),
              ),
              const SizedBox(height: 16),

              // Job Title
              TextField(
                controller: jobTitleController,
                decoration: inputDecoration("Job Title"),
              ),
              const SizedBox(height: 16),

              // Company Name
              TextField(
                controller: companyController,
                decoration: inputDecoration("Company Name"),
              ),
              const SizedBox(height: 16),

              // Employment Type Dropdown
              DropdownButtonFormField<String>(
                value: employmentType,
                items: employmentTypes.map((String type) {
                  return DropdownMenuItem<String>(
                    value: type,
                    child: Text(type),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    employmentType = newValue!;
                  });
                },
                decoration: inputDecoration("Employment Type"),
              ),
              const SizedBox(height: 16),

              // Start Date Picker
              GestureDetector(
                onTap: () => _selectDate(context, isStartDate: true),
                child: AbsorbPointer(
                  child: TextField(
                    decoration: inputDecoration("Start Date").copyWith(
                      suffixIcon: const Icon(LucideIcons.calendar, color: Colors.teal),
                    ),
                    controller: TextEditingController(
                      text: startDate != null
                          ? "${startDate!.day}/${startDate!.month}/${startDate!.year}"
                          : "",
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // End Date Picker
              if (!isCurrentlyWorking)
                GestureDetector(
                  onTap: () => _selectDate(context, isStartDate: false),
                  child: AbsorbPointer(
                    child: TextField(
                      decoration: inputDecoration("End Date").copyWith(
                        suffixIcon: const Icon(LucideIcons.calendar, color: Colors.teal),
                      ),
                      controller: TextEditingController(
                        text: endDate != null
                            ? "${endDate!.day}/${endDate!.month}/${endDate!.year}"
                            : "",
                      ),
                    ),
                  ),
                ),

              // "Currently Working Here" Checkbox
              CheckboxListTile(
                title: const Text("Currently Working Here"),
                value: isCurrentlyWorking,
                onChanged: (bool? value) {
                  setState(() {
                    isCurrentlyWorking = value!;
                    if (isCurrentlyWorking) {
                      endDate = null; // Clear end date if currently working
                    }
                  });
                },
                controlAffinity: ListTileControlAffinity.leading,
              ),
              const SizedBox(height: 16),

              // Location
              TextField(
                controller: locationController,
                decoration: inputDecoration("Location"),
              ),
              const SizedBox(height: 16),

              // Responsibilities
              TextField(
                controller: responsibilitiesController,
                decoration: inputDecoration("Job Responsibilities"),
                maxLines: 3,
              ),
              const SizedBox(height: 24),

              // Save Button
              ElevatedButton(
                onPressed: () {
                  // Handle save action
                },
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  backgroundColor: Colors.teal.shade800,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  "Save Work Experience",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// **Custom Input Decoration**
  InputDecoration inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.grey),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.teal, width: 2),
      ),
      labelStyle: const TextStyle(color: Colors.grey),
      floatingLabelStyle: const TextStyle(color: Colors.teal),
    );
  }
}
