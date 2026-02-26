// TODO: Create reusable widget components
// This file should include:
// - Stateless/Stateful widget
// - Customizable parameters
// - Clean separation of concerns

import 'package:flutter/material.dart';

class SampleWidget extends StatelessWidget {
  final String title;
  final VoidCallback? onTap;

  const SampleWidget({
    super.key,
    required this.title,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(8.0),
      child: ListTile(
        title: Text(title),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: onTap,
      ),
    );
  }
}

// TODO: Add more reusable widgets as needed
// Examples:
// - LoadingWidget
// - ErrorWidget
// - EmptyStateWidget
// - CustomButton
// - CustomTextField
