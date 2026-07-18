import 'package:flutter/material.dart';

/// Mirrors `components/Textarea.tsx`: a labeled multi-line field, 3 rows by default.
class KatKatTextarea extends StatelessWidget {
  final String? label;
  final TextEditingController? controller;
  final String? initialValue;
  final ValueChanged<String>? onChanged;
  final int minLines;

  const KatKatTextarea({
    super.key,
    this.label,
    this.controller,
    this.initialValue,
    this.onChanged,
    this.minLines = 3,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null) ...[
          Text(label!, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
          const SizedBox(height: 4),
        ],
        TextFormField(
          controller: controller,
          initialValue: controller == null ? initialValue : null,
          onChanged: onChanged,
          minLines: minLines,
          maxLines: null,
        ),
      ],
    );
  }
}
