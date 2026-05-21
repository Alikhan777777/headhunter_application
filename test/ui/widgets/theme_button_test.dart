import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_toolkit/golden_toolkit.dart';
import 'package:headhunter/components/theme_button.dart';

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
  group('ThemeButton', () {
    testWidgets('can build', (tester) async {
      // Arrange / Act
      await tester.pumpWidget(
        _buildWrappedWidget(ThemeButton(useLightMode: true, onPressed: (_) {})),
      );
      // Assert
      expect(find.byType(ThemeButton), findsOneWidget);
      expect(find.byIcon(Icons.light_mode), findsOneWidget);
    });

    testWidgets('can toggle off when tapped', (tester) async {
      // Arrange
      var useLightMode = true;
      await tester.pumpWidget(
        _buildWrappedWidget(
          ThemeButton(
            useLightMode: true,
            onPressed: (value) {
              useLightMode = value;
            },
          ),
        ),
      );
      // Act
      await tester.tap(find.byType(ThemeButton));
      await tester.pumpAndSettle();
      // Assert
      expect(useLightMode, isFalse);
    });

    testWidgets('can toggle on when tapped', (tester) async {
      // Arrange
      var useLightMode = false;
      await tester.pumpWidget(
        _buildWrappedWidget(
          ThemeButton(
            useLightMode: false,
            onPressed: (value) {
              useLightMode = value;
            },
          ),
        ),
      );
      // Act
      await tester.tap(find.byType(ThemeButton));
      await tester.pumpAndSettle();
      // Assert
      expect(useLightMode, isTrue);
    });
  });

  group('Golden Tests - ThemeButton', () {
    testGoldens('can support light theme', (tester) async {
      // Arrange
      final builder = GoldenBuilder.grid(columns: 2, widthToHeightRatio: 1)
        ..addScenario('Light - Light mode', ThemeButton(useLightMode: true, onPressed: (_) {}))
        ..addScenario('Light - Dark mode', ThemeButton(useLightMode: false, onPressed: (_) {}));
      // Act
      await tester.pumpWidgetBuilder(
        builder.build(),
        wrapper: materialAppWrapper(theme: ThemeData.light()),
      );
      // Assert
      await _screenMatchesGolden(tester, 'light_theme_button');
    });

    testGoldens('can support dark theme', (tester) async {
      // Arrange
      final builder = GoldenBuilder.grid(columns: 2, widthToHeightRatio: 1)
        ..addScenario('Dark - Light mode', ThemeButton(useLightMode: true, onPressed: (_) {}))
        ..addScenario('Dark - Dark mode', ThemeButton(useLightMode: false, onPressed: (_) {}));
      // Act
      await tester.pumpWidgetBuilder(
        builder.build(),
        wrapper: materialAppWrapper(theme: ThemeData.dark()),
      );
      // Assert
      await _screenMatchesGolden(tester, 'dark_theme_button');
    });
  });
}
