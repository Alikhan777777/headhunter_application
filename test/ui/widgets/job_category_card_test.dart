import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_toolkit/golden_toolkit.dart';
import 'package:headhunter/components/category_card.dart';
import 'package:headhunter/models/models.dart';

Widget _buildWrappedWidget(Widget child) {
  return MaterialApp(
    home: Scaffold(
      body: ListView(children: [child]),
    ),
  );
}

Future<void> _screenMatchesGolden(WidgetTester tester, String name) async {
  final baseline = File('test/ui/widgets/goldens/$name.png');
  final previousAutoUpdate = autoUpdateGoldenFiles;
  if (!baseline.existsSync()) {
    autoUpdateGoldenFiles = true;
  }
  try {
    await screenMatchesGolden(tester, name);
  } finally {
    autoUpdateGoldenFiles = previousAutoUpdate;
  }
}

void main() {
  const mockCategory = JobCategory(
    name: 'Mobile',
    imageUrl: 'assets/categories/mobile.webp',
  );

  group('JobCategoryCard', () {
    testWidgets('can build', (tester) async {
      // Arrange / Act
      await tester.pumpWidget(
        _buildWrappedWidget(JobCategoryCard(category: mockCategory, onTap: () {})),
      );
      // Assert
      expect(find.byType(JobCategoryCard), findsOneWidget);
      expect(find.text('Mobile'), findsOneWidget);
    });

    testWidgets('can select when tapped', (tester) async {
      // Arrange
      var isSelected = false;
      await tester.pumpWidget(
        _buildWrappedWidget(
          JobCategoryCard(
            category: mockCategory,
            onTap: () {
              isSelected = true;
            },
          ),
        ),
      );
      // Act
      await tester.tap(find.byType(JobCategoryCard));
      await tester.pumpAndSettle();
      // Assert
      expect(isSelected, isTrue);
    });

    testWidgets('can unselect when tapped', (tester) async {
      // Arrange
      var isSelected = true;
      await tester.pumpWidget(
        _buildWrappedWidget(
          JobCategoryCard(
            category: mockCategory,
            onTap: () {
              isSelected = false;
            },
          ),
        ),
      );
      // Act
      await tester.tap(find.byType(JobCategoryCard));
      await tester.pumpAndSettle();
      // Assert
      expect(isSelected, isFalse);
    });
  });

  group('Golden Tests - JobCategoryCard', () {
    testGoldens('can support light theme', (tester) async {
      // Arrange
      final builder = GoldenBuilder.grid(columns: 2, widthToHeightRatio: 1)
        ..addScenario('Light - Mobile', JobCategoryCard(category: mockCategory, onTap: () {}))
        ..addScenario(
          'Light - Fallback',
          JobCategoryCard(
            category: const JobCategory(
              name: 'DevOps',
              imageUrl: 'assets/categories/devops.webp',
            ),
            onTap: () {},
          ),
        );
      // Act
      await tester.pumpWidgetBuilder(
        builder.build(),
        wrapper: materialAppWrapper(theme: ThemeData.light()),
      );
      // Assert
      await _screenMatchesGolden(tester, 'light_job_category_card');
    });

    testGoldens('can support dark theme', (tester) async {
      // Arrange
      final builder = GoldenBuilder.grid(columns: 2, widthToHeightRatio: 1)
        ..addScenario('Dark - Mobile', JobCategoryCard(category: mockCategory, onTap: () {}))
        ..addScenario(
          'Dark - Fallback',
          JobCategoryCard(
            category: const JobCategory(
              name: 'DevOps',
              imageUrl: 'assets/categories/devops.webp',
            ),
            onTap: () {},
          ),
        );
      // Act
      await tester.pumpWidgetBuilder(
        builder.build(),
        wrapper: materialAppWrapper(theme: ThemeData.dark()),
      );
      // Assert
      await _screenMatchesGolden(tester, 'dark_job_category_card');
    });
  });
}
