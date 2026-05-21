import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_toolkit/golden_toolkit.dart';
import 'package:headhunter/components/company_landscape_card.dart';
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
  const mockCompany = Company(
    'company-1',
    'TechVision Inc',
    'Tech & Software',
    '123 Innovation Drive',
    'Software, Technology',
    'assets/companies/techvision.webp',
    2.1,
    4.8,
    [
      JobPosition(name: 'Senior Flutter Developer'),
      JobPosition(name: 'Backend Engineer'),
    ],
  );

  group('CompanyCard', () {
    testWidgets('can build', (tester) async {
      // Arrange / Act
      await tester.pumpWidget(
        _buildWrappedWidget(CompanyCard(company: mockCompany, onTap: () {})),
      );
      // Assert
      expect(find.byType(CompanyCard), findsOneWidget);
      expect(find.text('TechVision Inc'), findsOneWidget);
      expect(find.text('Tech & Software'), findsOneWidget);
    });

    testWidgets('can select when tapped', (tester) async {
      // Arrange
      var isSelected = false;
      await tester.pumpWidget(
        _buildWrappedWidget(
          CompanyCard(
            company: mockCompany,
            onTap: () {
              isSelected = true;
            },
          ),
        ),
      );
      // Act
      await tester.tap(find.byType(CompanyCard));
      await tester.pumpAndSettle();
      // Assert
      expect(isSelected, isTrue);
    });

    testWidgets('can unselect when tapped', (tester) async {
      // Arrange
      var isSelected = true;
      await tester.pumpWidget(
        _buildWrappedWidget(
          CompanyCard(
            company: mockCompany,
            onTap: () {
              isSelected = false;
            },
          ),
        ),
      );
      // Act
      await tester.tap(find.byType(CompanyCard));
      await tester.pumpAndSettle();
      // Assert
      expect(isSelected, isFalse);
    });
  });

  group('Golden Tests - CompanyCard', () {
    testGoldens('can support light theme', (tester) async {
      // Arrange
      final builder = GoldenBuilder.grid(columns: 2, widthToHeightRatio: 1)
        ..addScenario('Light - Many jobs', CompanyCard(company: mockCompany, onTap: () {}))
        ..addScenario(
          'Light - Empty logo',
          CompanyCard(
            company: const Company(
              'company-2',
              'Nova Labs',
              'AI',
              '',
              '',
              'assets/companies/dataflow.webp',
              0,
              4.2,
              [],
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
      await _screenMatchesGolden(tester, 'light_company_card');
    });

    testGoldens('can support dark theme', (tester) async {
      // Arrange
      final builder = GoldenBuilder.grid(columns: 2, widthToHeightRatio: 1)
        ..addScenario('Dark - Many jobs', CompanyCard(company: mockCompany, onTap: () {}))
        ..addScenario(
          'Dark - Empty logo',
          CompanyCard(
            company: const Company(
              'company-2',
              'Nova Labs',
              'AI',
              '',
              '',
              'assets/companies/dataflow.webp',
              0,
              4.2,
              [],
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
      await _screenMatchesGolden(tester, 'dark_company_card');
    });
  });
}
