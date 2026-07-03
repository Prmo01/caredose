import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/patient.dart';

class PatientCard extends StatelessWidget {
  final Patient patient;
  final VoidCallback? onTap;

  const PatientCard({
    super.key,
    required this.patient,
    this.onTap,
  });

  Color _getConditionColor(String condition) {
    switch (condition.toLowerCase()) {
      case 'hypertension':
        return AppColors.error;
      case 'diabetes type 2':
        return AppColors.warning;
      case 'heart disease':
        return const Color(0xFFE91E63);
      default:
        return AppColors.blue;
    }
  }

  @override
  Widget build(BuildContext context) {
    final conditionColor = _getConditionColor(patient.condition);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F7FA),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            // Avatar
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                gradient: AppColors.lightGradient,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                patient.avatarIcon,
                color: AppColors.blueDark,
                size: 28,
              ),
            ),
            const SizedBox(width: 14),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    patient.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${patient.age} years old • ${patient.gender}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            // Condition Tag
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: conditionColor.withAlpha(26),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                patient.condition,
                style: TextStyle(
                  color: conditionColor,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
