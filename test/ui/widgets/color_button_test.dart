import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_toolkit/golden_toolkit.dart';
import 'package:headhunter/components/color_button.dart';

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
  const mockColor = Colors.blue;

  group('ColorButton', () {
    testWidgets('can build', (tester) async {
      // Arrange / Act
      await tester.pumpWidget(
        _buildWrappedWidget(ColorButton(color: mockColor, selected: true, onPressed: () {})),
      );
      // Assert
      expect(find.byType(ColorButton), findsOneWidget);
      expect(find.byType(InkWell), findsOneWidget);
    });

    testWidgets('can select when tapped', (tester) async {
      // Arrange
      var isSelected = false;
      await tester.pumpWidget(
        _buildWrappedWidget(
          ColorButton(
            color: mockColor,
            selected: false,
            onPressed: () {
              isSelected = true;
            },
          ),
        ),
      );
      // Act
      await tester.tap(find.byType(ColorButton));
      await tester.pumpAndSettle();
      // Assert
      expect(isSelected, isTrue);
    });

    testWidgets('can unselect when tapped', (tester) async {
      // Arrange
      var isSelected = true;
      await tester.pumpWidget(
        _buildWrappedWidget(
          ColorButton(
            color: mockColor,
            selected: true,
            onPressed: () {
              isSelected = false;
            },
          ),
        ),
      );
      // Act
      await tester.tap(find.byType(ColorButton));
      await tester.pumpAndSettle();
      // Assert
      expect(isSelected, isFalse);
    });
  });

  group('Golden Tests - ColorButton', () {
    testGoldens('can support light theme', (tester) async {
      // Arrange
      final builder = GoldenBuilder.grid(columns: 2, widthToHeightRatio: 1)
        ..addScenario('Light - Selected', ColorButton(color: mockColor, selected: true, onPressed: () {}))
        ..addScenario('Light - Unselected', ColorButton(color: mockColor, selected: false, onPressed: () {}));
      // Act
      await tester.pumpWidgetBuilder(
        builder.build(),
        wrapper: materialAppWrapper(theme: ThemeData.light()),
      );
      // Assert
      await _screenMatchesGolden(tester, 'light_color_button');
    });

    testGoldens('can support dark theme', (tester) async {
      // Arrange
      final builder = GoldenBuilder.grid(columns: 2, widthToHeightRatio: 1)
        ..addScenario('Dark - Selected', ColorButton(color: mockColor, selected: true, onPressed: () {}))
        ..addScenario('Dark - Unselected', ColorButton(color: mockColor, selected: false, onPressed: () {}));
      // Act
      await tester.pumpWidgetBuilder(
        builder.build(),
        wrapper: materialAppWrapper(theme: ThemeData.dark()),
      );
      // Assert
      await _screenMatchesGolden(tester, 'dark_color_button');
    });
  });
}
