import 'package:flutter/material.dart';

/// Picks a calendar date and clock time (HeadHunter interview appointment).
Future<DateTime?> pickAppointmentDateTime(BuildContext context) async {
  final now = DateTime.now();
  final firstDate = now.add(const Duration(days: 1));

  final date = await showDatePicker(
    context: context,
    initialDate: firstDate,
    firstDate: firstDate,
    lastDate: now.add(const Duration(days: 90)),
    helpText: 'Select appointment date',
  );
  if (date == null || !context.mounted) return null;

  final time = await showTimePicker(
    context: context,
    initialTime: const TimeOfDay(hour: 10, minute: 0),
    helpText: 'Select exact time',
  );
  if (time == null || !context.mounted) return null;

  return DateTime(
    date.year,
    date.month,
    date.day,
    time.hour,
    time.minute,
  );
}
