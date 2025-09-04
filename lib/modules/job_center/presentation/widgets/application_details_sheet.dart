import 'package:flutter/material.dart';
import 'package:family_bottom_sheet/family_bottom_sheet.dart';

import '../../models/job_application.dart';

import 'application_details_page.dart';

/// Call this from anywhere to open the details sheet.
void showApplicationDetails(BuildContext context, JobApplication app) {
  FamilyModalSheet.showMaterialDefault<void>(
    context: context,
    builder: (ctx) => ApplicationDetailsPage(app: app),
    showDragHandle: true,
    isDismissible: true,
    isScrollControlled: true,
    useSafeArea: true,
    contentBackgroundColor: Theme.of(context).colorScheme.surface,
  );
}
