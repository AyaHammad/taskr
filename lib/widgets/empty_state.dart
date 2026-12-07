import 'package:flutter/material.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({super.key});
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'No tasks found',
        style: Theme.of(context).textTheme.bodyLarge,
      ),
    );
  }
}
