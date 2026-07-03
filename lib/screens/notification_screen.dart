import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

class PillNotification {
  final String id;
  final String patientName;
  final String pillName;
  final int compartment;
  final String status; // 'Taken', 'Missed'
  final DateTime time;
  final DateTime scheduledTime;

  PillNotification({
    required this.id,
    required this.patientName,
    required this.pillName,
    required this.compartment,
    required this.status,
    required this.time,
    required this.scheduledTime,
  });

  String get formattedTime {
    final hour = time.hour > 12 ? time.hour - 12 : (time.hour == 0 ? 12 : time.hour);
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }

  String get formattedScheduledTime {
    final hour = scheduledTime.hour > 12 ? scheduledTime.hour - 12 : (scheduledTime.hour == 0 ? 12 : scheduledTime.hour);
    final minute = scheduledTime.minute.toString().padLeft(2, '0');
    final period = scheduledTime.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }
}

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final List<PillNotification> _notifications = [
    PillNotification(
      id: '1',
      patientName: 'Maria Santos',
      pillName: 'Blood Pressure Medicine',
      compartment: 1,
      status: 'Taken',
      time: DateTime.now().subtract(const Duration(minutes: 5)),
      scheduledTime: DateTime.now().subtract(const Duration(minutes: 10)),
    ),
    PillNotification(
      id: '2',
      patientName: 'Jose Reyes',
      pillName: 'Insulin Injection',
      compartment: 3,
      status: 'Missed',
      time: DateTime.now().subtract(const Duration(hours: 3)),
      scheduledTime: DateTime.now().subtract(const Duration(hours: 3, minutes: 30)),
    ),
    PillNotification(
      id: '3',
      patientName: 'Maria Santos',
      pillName: 'Evening BP Check',
      compartment: 2,
      status: 'Taken',
      time: DateTime.now().subtract(const Duration(hours: 14)),
      scheduledTime: DateTime.now().subtract(const Duration(hours: 14, minutes: 2)),
    ),
    PillNotification(
      id: '4',
      patientName: 'Jose Reyes',
      pillName: 'Insulin Injection',
      compartment: 3,
      status: 'Taken',
      time: DateTime.now().subtract(const Duration(days: 1, hours: 2)),
      scheduledTime: DateTime.now().subtract(const Duration(days: 1, hours: 2)),
    ),
    PillNotification(
      id: '5',
      patientName: 'Maria Santos',
      pillName: 'Blood Pressure Medicine',
      compartment: 1,
      status: 'Missed',
      time: DateTime.now().subtract(const Duration(days: 1, hours: 6)),
      scheduledTime: DateTime.now().subtract(const Duration(days: 1, hours: 6)),
    ),
  ];

  String _selectedFilter = 'All'; // 'All', 'Taken', 'Missed'

  List<PillNotification> get _filteredNotifications {
    if (_selectedFilter == 'All') return _notifications;
    return _notifications.where((n) => n.status == _selectedFilter).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Notifications',
          style: GoogleFonts.poppins(
            color: AppColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Filter Pills Selector
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                children: [
                  _buildFilterButton('All'),
                  const SizedBox(width: 8),
                  _buildFilterButton('Taken'),
                  const SizedBox(width: 8),
                  _buildFilterButton('Missed'),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // Notifications List
            Expanded(
              child: _filteredNotifications.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: const BoxDecoration(
                              color: Color(0xFFF5F7FA),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.notifications_off_outlined,
                              size: 48,
                              color: AppColors.textHint,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No notifications found',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Compliance updates will appear here.',
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              color: AppColors.textHint,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: _filteredNotifications.length,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemBuilder: (context, index) {
                        final notification = _filteredNotifications[index];
                        return _buildNotificationCard(notification);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterButton(String filter) {
    final isSelected = _selectedFilter == filter;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFilter = filter;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.blue : const Color(0xFFF5F7FA),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.blue : Colors.transparent,
          ),
        ),
        child: Text(
          filter,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationCard(PillNotification notification) {
    final isTaken = notification.status == 'Taken';
    final statusColor = isTaken ? AppColors.success : AppColors.error;
    
    // Check if notification is from today or yesterday
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final notificationDate = DateTime(notification.time.year, notification.time.month, notification.time.day);

    String dateHeader = '';
    if (notificationDate == today) {
      dateHeader = 'Today';
    } else if (notificationDate == yesterday) {
      dateHeader = 'Yesterday';
    } else {
      dateHeader = '${notification.time.month}/${notification.time.day}/${notification.time.year}';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 8, bottom: 8),
          child: Text(
            '$dateHeader • ${notification.formattedTime}',
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textHint,
            ),
          ),
        ),
        Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F7FA),
            borderRadius: BorderRadius.circular(20),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: statusColor.withAlpha(26),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isTaken ? Icons.check_circle_outline_rounded : Icons.cancel_outlined,
                color: statusColor,
                size: 24,
              ),
            ),
            title: RichText(
              text: TextSpan(
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: AppColors.textPrimary,
                ),
                children: [
                  TextSpan(
                    text: notification.patientName,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(
                    text: isTaken ? ' took ' : ' missed ',
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  TextSpan(
                    text: notification.pillName,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 6),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.blue.withAlpha(26),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'Compartment ${notification.compartment}',
                        style: const TextStyle(
                          color: AppColors.blue,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        isTaken
                            ? 'Taken at ${notification.formattedTime} (Scheduled: ${notification.formattedScheduledTime})'
                            : 'Scheduled for ${notification.formattedScheduledTime}',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: statusColor.withAlpha(26),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                notification.status,
                style: TextStyle(
                  color: statusColor,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
