import 'package:flutter/material.dart';

/// Modern form action buttons row (Cancel + Submit).
class FormActionButtons extends StatelessWidget {
  const FormActionButtons({
    required this.onCancel,
    required this.onSubmit,
    required this.submitLabel,
    this.isLoading = false,
    this.gradientColors,
    super.key,
  });

  final VoidCallback onCancel;
  final VoidCallback onSubmit;
  final String submitLabel;
  final bool isLoading;
  final List<Color>? gradientColors;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        OutlinedButton(
          onPressed: isLoading ? null : onCancel,
          child: const Text('Annulla'),
        ),
        const SizedBox(width: 16),
        FilledButton.icon(
          onPressed: isLoading ? null : onSubmit,
          icon: isLoading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.check, size: 18),
          label: Text(submitLabel),
        ),
      ],
    );
  }
}
