import 'package:flutter/material.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:go_router/go_router.dart';

class AwesomeDialogHelper {
  void showApplicationStatus({
    required BuildContext context,
    required bool success,
    required String jobTitle,
  }) {
    AwesomeDialog(
      context: context,
      dialogType: success ? DialogType.success : DialogType.error,
      animType: AnimType.bottomSlide,
      title: success ? 'Application Succes!' : 'Application Failed',
      desc: success
          ? 'You have successfully applied for "$jobTitle".'
          : 'There was a problem applying for "$jobTitle". Please try again.',
      btnOkOnPress: () {
        context.go('/work-abroad/home');
      },
    ).show();
  }
}
