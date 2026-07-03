import 'package:flutter/material.dart';

class Patient {
  final String id;
  final String name;
  final int age;
  final String gender;
  final String condition;
  final String emergencyContact;
  final String notes;
  final IconData avatarIcon;

  Patient({
    required this.id,
    required this.name,
    required this.age,
    required this.gender,
    required this.condition,
    required this.emergencyContact,
    this.notes = '',
    this.avatarIcon = Icons.person,
  });

  /// Mock data for UI development
  static List<Patient> mockPatients = [
    Patient(
      id: '1',
      name: 'Maria Santos',
      age: 78,
      gender: 'Female',
      condition: 'Hypertension',
      emergencyContact: '+63 912 345 6789',
      notes: 'Needs blood pressure monitoring twice daily.',
      avatarIcon: Icons.elderly_woman,
    ),
    Patient(
      id: '2',
      name: 'Jose Reyes',
      age: 82,
      gender: 'Male',
      condition: 'Diabetes Type 2',
      emergencyContact: '+63 917 654 3210',
      notes: 'Insulin injection before meals. Monitor blood sugar.',
      avatarIcon: Icons.elderly,
    ),
    Patient(
      id: '3',
      name: 'Rosa Cruz',
      age: 75,
      gender: 'Female',
      condition: 'Arthritis',
      emergencyContact: '+63 918 111 2233',
      notes: 'Physical therapy on Mondays and Thursdays.',
      avatarIcon: Icons.elderly_woman,
    ),
    Patient(
      id: '4',
      name: 'Pedro Garcia',
      age: 88,
      gender: 'Male',
      condition: 'Heart Disease',
      emergencyContact: '+63 919 444 5566',
      notes: 'Daily heart medication at 8 AM and 8 PM.',
      avatarIcon: Icons.elderly,
    ),
  ];
}
