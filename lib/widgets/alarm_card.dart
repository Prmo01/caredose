import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../models/alarm.dart';

class AlarmCard extends StatelessWidget {
  final Alarm alarm;
  final ValueChanged<bool>? onToggle;

  const AlarmCard({
    super.key,
    required this.alarm,
    this.onToggle,
  });

  @override
  Widget build(BuildContext context) {

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F7FA),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Opacity(
        opacity: alarm.isActive ? 1.0 : 0.5,
        child: Row(
          children: [
            // Time
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                gradient: alarm.isActive
                    ? AppColors.primaryGradient
                    : null,
                color: alarm.isActive ? null : AppColors.divider,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${alarm.time.hourOfPeriod == 0 ? 12 : alarm.time.hourOfPeriod}:${alarm.time.minute.toString().padLeft(2, '0')}',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: alarm.isActive
                          ? Colors.white
                          : AppColors.textSecondary,
                    ),
                  ),
                  Text(
                    alarm.time.period == DayPeriod.am ? 'AM' : 'PM',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: alarm.isActive
                          ? Colors.white.withAlpha(204)
                          : AppColors.textHint,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    alarm.title,
                    style: Theme.of(context).textTheme.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    alarm.patientName,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.blue,
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [

                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.blue.withAlpha(26),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Compartment ${alarm.compartment}',
                          style: TextStyle(
                            color: AppColors.blue,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(Icons.repeat,
                          size: 12, color: AppColors.textSecondary),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          alarm.repeatText,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                fontSize: 11,
                              ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Toggle
            Switch(
              value: alarm.isActive,
              onChanged: onToggle,
              activeThumbColor: AppColors.blue,
              activeTrackColor: AppColors.blueLight,
              inactiveThumbColor: AppColors.textHint,
              inactiveTrackColor: AppColors.divider,
            ),
          ],
        ),
      ),
    );
  }
}
