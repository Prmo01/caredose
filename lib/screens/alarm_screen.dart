import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../models/alarm.dart';
import '../widgets/alarm_card.dart';
import 'edit_alarm_screen.dart';
import '../models/device.dart';
import 'add_device_wizard_screen.dart';

class AlarmScreen extends StatefulWidget {
  const AlarmScreen({super.key});

  @override
  State<AlarmScreen> createState() => _AlarmScreenState();
}

class _AlarmScreenState extends State<AlarmScreen> {
  final List<Alarm> _alarms = Alarm.mockAlarms;
  final _deviceManager = DeviceManager();

  @override
  void initState() {
    super.initState();
    _deviceManager.addListener(_onDeviceChanged);
  }

  @override
  void dispose() {
    _deviceManager.removeListener(_onDeviceChanged);
    super.dispose();
  }

  void _onDeviceChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _showDeviceSelector() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return _DeviceSelectorBottomSheet(
          deviceManager: _deviceManager,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeCount = _alarms.where((a) => a.isActive).length;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pill Reminders',
                        style: GoogleFonts.poppins(
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      GestureDetector(
                        onTap: _showDeviceSelector,
                        behavior: HitTestBehavior.opaque,
                        child: Row(
                          children: [
                            Icon(Icons.router_rounded, size: 16, color: AppColors.textSecondary),
                            const SizedBox(width: 6),
                            Text(
                              _deviceManager.selectedDevice.name,
                              style: GoogleFonts.inter(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: AppColors.textSecondary),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.blue.withAlpha(26),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '$activeCount active',
                      style: TextStyle(
                        color: AppColors.blue,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              // Summary Banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F7FA),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.blue.withAlpha(26),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child:
                          const Icon(Icons.medication_liquid_rounded, color: AppColors.blue, size: 28),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${_alarms.length} Total Pills',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$activeCount active • ${_alarms.length - activeCount} inactive',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              // Alarm List (Always 3 Boxes)
              Expanded(
                child: ListView.builder(
                  itemCount: _alarms.length,
                  padding: const EdgeInsets.only(bottom: 20),
                  itemBuilder: (context, index) {
                    return GestureDetector(
                      onTap: () async {
                        final updatedAlarm = await Navigator.of(context).push<Alarm>(
                          MaterialPageRoute(
                            builder: (_) => EditAlarmScreen(alarm: _alarms[index]),
                          ),
                        );
                        if (updatedAlarm != null) {
                          setState(() {
                            _alarms[index] = updatedAlarm;
                          });
                        }
                      },
                      child: AlarmCard(
                        alarm: _alarms[index],
                        onToggle: (val) {
                          setState(() {
                            _alarms[index].isActive = val;
                          });
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DeviceSelectorBottomSheet extends StatefulWidget {
  final DeviceManager deviceManager;

  const _DeviceSelectorBottomSheet({
    required this.deviceManager,
  });

  @override
  State<_DeviceSelectorBottomSheet> createState() => _DeviceSelectorBottomSheetState();
}

class _DeviceSelectorBottomSheetState extends State<_DeviceSelectorBottomSheet> {
  @override
  void initState() {
    super.initState();
    widget.deviceManager.addListener(_onChanged);
  }

  @override
  void dispose() {
    widget.deviceManager.removeListener(_onChanged);
    super.dispose();
  }

  void _onChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _showAddEditDeviceDialog(BuildContext context, {IoTDevice? device}) {
    final controller = TextEditingController(text: device?.name ?? '');
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            device == null ? 'Add Pillbox' : 'Rename Pillbox',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: AppColors.textPrimary),
          ),
          content: TextField(
            controller: controller,
            decoration: InputDecoration(
              hintText: 'e.g., Bedroom Pillbox',
              hintStyle: GoogleFonts.inter(color: AppColors.textHint),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.blue, width: 2),
              ),
            ),
            autofocus: true,
            textCapitalization: TextCapitalization.words,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: GoogleFonts.poppins(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.blue,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              ),
              onPressed: () {
                if (controller.text.trim().isNotEmpty) {
                  if (device == null) {
                    widget.deviceManager.addDevice(controller.text.trim());
                  } else {
                    widget.deviceManager.updateDeviceName(device.id, controller.text.trim());
                  }
                  Navigator.pop(context);
                }
              },
              child: Text(
                'Save',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showDeleteDeviceDialog(BuildContext context, IoTDevice device) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            'Delete Pillbox?',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              color: AppColors.error,
            ),
          ),
          content: Text(
            'Are you sure you want to delete "${device.name}"? This will disconnect the device from the app.',
            style: GoogleFonts.inter(color: AppColors.textPrimary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: GoogleFonts.poppins(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              ),
              onPressed: () {
                widget.deviceManager.deleteDevice(device.id);
                Navigator.pop(context);
              },
              child: Text(
                'Delete',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final devices = widget.deviceManager.devices;
    final selectedIdx = widget.deviceManager.selectedDeviceIndex;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.only(
        top: 20,
        left: 24,
        right: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 48,
              height: 5,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Select Active Pillbox',
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              IconButton(
                onPressed: () {
                  Navigator.pop(context); // Close bottom sheet
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const AddDeviceWizardScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.add_circle_outline_rounded, color: AppColors.blue, size: 28),
                tooltip: 'Add new device',
              ),
            ],
          ),
          const SizedBox(height: 16),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 300),
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: devices.length,
              itemBuilder: (context, index) {
                final device = devices[index];
                final isSelected = index == selectedIdx;

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.blue.withAlpha(12) : const Color(0xFFF5F7FA),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected ? AppColors.blue.withAlpha(50) : Colors.transparent,
                      width: 1.5,
                    ),
                  ),
                  child: ListTile(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    onTap: () {
                      widget.deviceManager.selectDevice(index);
                      Navigator.pop(context);
                    },
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.blue.withAlpha(26) : Colors.white,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.router_rounded,
                        color: isSelected ? AppColors.blue : AppColors.textSecondary,
                        size: 22,
                      ),
                    ),
                    title: Text(
                      device.name,
                      style: GoogleFonts.poppins(
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                        color: isSelected ? AppColors.blueDark : AppColors.textPrimary,
                      ),
                    ),
                    subtitle: Text(
                      '3 compartments',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: AppColors.textHint,
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit_outlined, size: 20),
                          color: AppColors.textSecondary,
                          onPressed: () => _showAddEditDeviceDialog(context, device: device),
                        ),
                        if (devices.length > 1)
                          IconButton(
                            icon: const Icon(Icons.delete_outline_rounded, size: 20),
                            color: AppColors.error,
                            onPressed: () => _showDeleteDeviceDialog(context, device),
                          ),
                        if (isSelected) ...[
                          const SizedBox(width: 8),
                          const Icon(Icons.check_circle_rounded, color: AppColors.blue, size: 22),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
