import 'package:flutter/material.dart';
import '../models/models.dart';

class JobCategoryCard extends StatelessWidget {
  const JobCategoryCard({
    super.key,
    required this.category,
    required this.onTap,
  });

  final JobCategory category;
  final VoidCallback onTap;

  IconData _iconForCategory(String categoryName) {
    final normalized = categoryName.toLowerCase();
    if (normalized.contains('frontend')) return Icons.web;
    if (normalized.contains('backend')) return Icons.dns;
    if (normalized.contains('mobile')) return Icons.phone_android;
    if (normalized.contains('data')) return Icons.analytics;
    if (normalized.contains('devops')) return Icons.settings_suggest;
    return Icons.work_outline;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              child: Image.asset(
                category.imageUrl,
                height: 100,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  height: 100,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                  ),
                  child: Icon(
                    _iconForCategory(category.name),
                    size: 42,
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                category.name,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}