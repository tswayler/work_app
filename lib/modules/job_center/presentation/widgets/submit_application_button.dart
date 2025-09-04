import 'package:flutter/material.dart';

class SubmitApplicationButton extends StatelessWidget {
  final bool isApplied;
  final bool isSubmitting;
  final VoidCallback onSubmit;

  const SubmitApplicationButton({
    super.key,
    required this.isApplied,
    required this.isSubmitting,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: isApplied || isSubmitting ? null : onSubmit,
        style: ElevatedButton.styleFrom(
          backgroundColor: isApplied
              ? colorScheme.surfaceContainerHighest
              : colorScheme.primary,
          disabledBackgroundColor: colorScheme.surfaceContainerHighest,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
        child: isSubmitting
            ? const SizedBox(
          height: 20,
          width: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: Colors.white,
          ),
        )
            : Text(
          isApplied ? 'Already Applied' : 'Submit Application',
          style: theme.textTheme.labelLarge?.copyWith(
            color: isApplied
                ? colorScheme.onSurfaceVariant
                : colorScheme.onPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
