import 'package:flutter/material.dart';
import '../models/models.dart';
import 'category_card.dart';

class JobCategorySection extends StatelessWidget {
  const JobCategorySection({
    super.key,
    required this.categories,
    required this.onCategoryTap,
  });

  final List<JobCategory> categories;
  final ValueChanged<String> onCategoryTap;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          const SizedBox(width: 4),
          ...categories.map(
                (category) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: SizedBox(
                width: 150,
                child: JobCategoryCard(
                  category: category,
                  onTap: () {
                    onCategoryTap(category.name);
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}