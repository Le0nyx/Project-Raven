import 'package:flutter/material.dart';

/// Widget for editing markdown content
class MarkdownEditorWidget extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;

  const MarkdownEditorWidget({
    super.key,
    required this.controller,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: TextField(
          controller: controller,
          maxLines: null,
          expands: true,
          style: const TextStyle(
            fontFamily: 'monospace',
            fontSize: 14,
          ),
          decoration: const InputDecoration(
            hintText: 'Start writing your markdown here...',
            border: InputBorder.none,
            filled: false,
            hintStyle: TextStyle(color: Colors.grey),
          ),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
