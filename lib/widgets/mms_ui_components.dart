// lib/widgets/mms_ui_components.dart
import 'package:flutter/material.dart';


class MMSCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  const MMSCard({super.key, required this.child, this.padding = const EdgeInsets.all(16)});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: Padding(padding: padding, child: child),
    );
  }
}

class MMSBadge extends StatelessWidget {
  final String label;
  final Color color;
  const MMSBadge({super.key, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color..withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color),
      ),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }
}