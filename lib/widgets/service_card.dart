import 'package:flutter/material.dart';

import '../models/service_item.dart';
import '../theme/app_theme.dart';
import '../utils/service_icons.dart';

class ServiceCard extends StatelessWidget {
  const ServiceCard({
    super.key,
    required this.item,
    required this.onEdit,
    required this.onDelete,
  });

  final ServiceItem item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  static const _accents = <String, Color>{
    'repair': Color(0xFFE07A2F),
    'cleaning': Color(0xFF1E9E9A),
    'delivery': Color(0xFF3F6FD1),
    'tech': Color(0xFF7B55C7),
    'food': Color(0xFFD6455D),
    'health': Color(0xFF2E9E5B),
    'education': Color(0xFFB7860B),
    'transport': Color(0xFF3B8EA5),
    'design': Color(0xFFC2478F),
  };

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final accent = _accents[item.iconKey] ?? AppTheme.forest;
    return Card(
      color: Colors.white,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: BoxDecoration(
          border: Border(left: BorderSide(color: accent, width: 6)),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(iconFor(item.iconKey), color: accent),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(item.title, style: text.titleMedium)),
              ],
            ),
            const SizedBox(height: 12),
            Text(item.description, style: text.bodyMedium),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit, size: 18),
                  label: const Text('Edit'),
                ),
                TextButton.icon(
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.red.shade700,
                  ),
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: const Text('Delete'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
