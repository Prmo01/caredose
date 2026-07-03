import 'package:flutter/material.dart';

class Alarm {
  final String id;
  final String patientId;
  final String patientName;
  final String title;
  final TimeOfDay time;
  final List<String> repeatDays;
  final int compartment; // 1, 2, or 3
  bool isActive;

  Alarm({
    required this.id,
    required this.patientId,
    required this.patientName,
    required this.title,
    required this.time,
    required this.repeatDays,
    required this.compartment,
    this.isActive = true,
  });

  String get formattedTime {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  String get repeatText {
    if (repeatDays.length == 7) return 'Every day';
    if (repeatDays.length == 5 &&
        !repeatDays.contains('Sat') &&
        !repeatDays.contains('Sun')) {
      return 'Weekdays';
    }
    if (repeatDays.length == 2 &&
        repeatDays.contains('Sat') &&
        repeatDays.contains('Sun')) {
      return 'Weekends';
    }
    return repeatDays.join(', ');
  }

  /// Mock data for UI development representing the 3 physical boxes
  static List<Alarm> mockAlarms = [
    Alarm(
      id: 'box_1',
      patientId: '1',
      patientName: 'Maria Santos',
      title: 'Blood Pressure Medicine',
      time: const TimeOfDay(hour: 8, minute: 0),
      repeatDays: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
      compartment: 1,
      isActive: true,
    ),
    Alarm(
      id: 'box_2',
      patientId: '1',
      patientName: 'Maria Santos',
      title: 'Evening BP Check',
      time: const TimeOfDay(hour: 20, minute: 0),
      repeatDays: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
      compartment: 2,
      isActive: false, // Box 2 is empty/inactive by default for demo
    ),
    Alarm(
      id: 'box_3',
      patientId: '2',
      patientName: 'Jose Reyes',
      title: 'Insulin',
      time: const TimeOfDay(hour: 12, minute: 0),
      repeatDays: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
      compartment: 3,
      isActive: true,
    ),
  ];
}
