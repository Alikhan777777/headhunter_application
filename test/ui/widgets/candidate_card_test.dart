import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_toolkit/golden_toolkit.dart';
import 'package:headhunter/components/post_card.dart';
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
  const mockCandidate = Candidate(
    id: 'candidate-1',
    firstName: 'Alice',
    lastName: 'Johnson',
    headline: 'Senior Flutter Developer',
    bio: 'Builds polished mobile apps.',
    profileImageUrl: 'assets/profile_pics/alice.webp',
    skills: ['Flutter', 'Dart', 'Firebase'],
    yearsExperience: 7,
    matchScore: 95,
  );

  group('CandidateCard', () {
    testWidgets('can build', (tester) async {
      // Arrange / Act
      await tester.pumpWidget(
        _buildWrappedWidget(CandidateCard(candidate: mockCandidate, onTap: () {})),
      );
      // Assert
      expect(find.byType(CandidateCard), findsOneWidget);
      expect(find.text('Alice Johnson'), findsOneWidget);
      expect(find.text('Senior Flutter Developer'), findsOneWidget);
    });

    testWidgets('can select when tapped', (tester) async {
      // Arrange
      var isSelected = false;
      await tester.pumpWidget(
        _buildWrappedWidget(
          CandidateCard(
            candidate: mockCandidate,
            onTap: () {
              isSelected = true;
            },
          ),
        ),
      );
      // Act
      await tester.tap(find.byType(CandidateCard));
      await tester.pumpAndSettle();
      // Assert
      expect(isSelected, isTrue);
    });

    testWidgets('can unselect when tapped', (tester) async {
      // Arrange
      var isSelected = true;
      await tester.pumpWidget(
        _buildWrappedWidget(
          CandidateCard(
            candidate: mockCandidate,
            onTap: () {
              isSelected = false;
            },
          ),
        ),
      );
      // Act
      await tester.tap(find.byType(CandidateCard));
      await tester.pumpAndSettle();
      // Assert
      expect(isSelected, isFalse);
    });
  });

  group('Golden Tests - CandidateCard', () {
    testGoldens('can support light theme', (tester) async {
      // Arrange
      final builder = GoldenBuilder.grid(columns: 2, widthToHeightRatio: 1)
        ..addScenario(
          'Light - Primary',
          CandidateCard(candidate: mockCandidate, onTap: () {}),
        )
        ..addScenario(
          'Light - Short skills',
          CandidateCard(
            candidate: const Candidate(
              firstName: 'Robert',
              lastName: 'Chen',
              headline: 'Full Stack Developer',
              profileImageUrl: 'assets/profile_pics/robert.webp',
              skills: ['React'],
              yearsExperience: 6,
              matchScore: 88,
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
      await _screenMatchesGolden(tester, 'light_candidate_card');
    });

    testGoldens('can support dark theme', (tester) async {
      // Arrange
      final builder = GoldenBuilder.grid(columns: 2, widthToHeightRatio: 1)
        ..addScenario(
          'Dark - Primary',
          CandidateCard(candidate: mockCandidate, onTap: () {}),
        )
        ..addScenario(
          'Dark - Short skills',
          CandidateCard(
            candidate: const Candidate(
              firstName: 'Robert',
              lastName: 'Chen',
              headline: 'Full Stack Developer',
              profileImageUrl: 'assets/profile_pics/robert.webp',
              skills: ['React'],
              yearsExperience: 6,
              matchScore: 88,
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
      await _screenMatchesGolden(tester, 'dark_candidate_card');
    });
  });
}
