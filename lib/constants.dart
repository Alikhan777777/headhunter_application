import 'package:flutter/material.dart';

enum ColorSelection {
  blue(Color(0xFF0061A4)),
  teal(Color(0xFF0D7FB3)),
  cyan(Color(0xFF00B4D8)),
  green(Color(0xFF00A878)),
  purple(Color(0xFF7209B7));

  const ColorSelection(this.color);
  final Color color;
}

/// Employee app tabs (`/0` … `/4`).
enum HeadHunterTab {
  home('0'),
  jobs('1'),
  chat('2'),
  applications('3'),
  account('4');

  const HeadHunterTab(this.value);
  final String value;

  static const maxIndex = 4;
}

/// Recruiter app tabs (`/recruiter/0` … `/recruiter/2`).
enum RecruiterTab {
  explore('0'),
  chat('1'),
  account('2');

  const RecruiterTab(this.value);
  final String value;

  static const maxIndex = 2;
}
