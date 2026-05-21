import 'package:flutter/material.dart';

class ThemeButton extends StatelessWidget {
  const ThemeButton({
    super.key,
    required this.useLightMode,
    required this.onPressed,
  });

  final bool useLightMode;
  final ValueChanged<bool> onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: useLightMode
          ? const Icon(Icons.light_mode)
          : const Icon(Icons.dark_mode),
      onPressed: () {
        onPressed(!useLightMode);
      },
    );
  }
}