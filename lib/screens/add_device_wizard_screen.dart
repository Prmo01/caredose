import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../models/device.dart';

class AddDeviceWizardScreen extends StatefulWidget {
  const AddDeviceWizardScreen({super.key});

  @override
  State<AddDeviceWizardScreen> createState() => _AddDeviceWizardScreenState();
}

class _AddDeviceWizardScreenState extends State<AddDeviceWizardScreen> with SingleTickerProviderStateMixin {
  final PageController _pageController = PageController();
  final _deviceNameController = TextEditingController(text: 'My Pillbox');
  final _wifiSsidController = TextEditingController(text: 'HomeWiFi_2.4G');
  final _wifiPasswordController = TextEditingController();
  
  int _currentStep = 0;
  final int _totalSteps = 3;
  
  // Bluetooth Scanning simulation states
  bool _isScanning = true;
  bool _isConnecting = false;
  String? _selectedBleDevice;
  final List<Map<String, String>> _discoveredDevices = [];
  Timer? _scanTimer;
  
  // Radar pulse animation
  late AnimationController _radarController;

  @override
  void initState() {
    super.initState();
    _radarController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
    _startBleScan();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _deviceNameController.dispose();
    _wifiSsidController.dispose();
    _wifiPasswordController.dispose();
    _scanTimer?.cancel();
    _radarController.dispose();
    super.dispose();
  }

  void _startBleScan() {
    setState(() {
      _isScanning = true;
      _discoveredDevices.clear();
      _selectedBleDevice = null;
    });

    _scanTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _isScanning = false;
          _discoveredDevices.addAll([
            {'name': 'CareDose Pillbox (v1.0)', 'rssi': 'Strong (-54 dBm)', 'id': 'CD:E4:91:A2:30:11'},
            {'name': 'CareDose Pillbox (v1.0)', 'rssi': 'Weak (-82 dBm)', 'id': 'CD:E4:91:A2:30:45'},
          ]);
        });
      }
    });
  }

  void _connectToBleDevice(String name) {
    setState(() {
      _isConnecting = true;
      _selectedBleDevice = name;
    });

    // Simulate pairing handshakes over BLE
    Timer(const Duration(milliseconds: 1500), () {
      if (mounted) {
        setState(() {
          _isConnecting = false;
        });
        _nextStep();
      }
    });
  }

  void _nextStep() {
    if (_currentStep < _totalSteps - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _sendCredentialsAndFinish();
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      if (_currentStep - 1 == 1) {
        // Re-start scan if moving back to scanning screen
        _startBleScan();
      }
    }
  }

  void _sendCredentialsAndFinish() {
    final name = _deviceNameController.text.trim();
    final wifiSsid = _wifiSsidController.text.trim();
    
    if (name.isEmpty || wifiSsid.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please enter Wi-Fi details and name the device.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    // Show loading overlay during simulated BLE provisioning
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return _BleProvisioningProgressDialog(
          onComplete: () {
            Navigator.pop(context); // Close loading dialog
            _showSuccessDialog(name);
          },
        );
      },
    );
  }

  void _showSuccessDialog(String name) {
    DeviceManager().addDevice(name);
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.success.withAlpha(26),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_rounded,
                color: AppColors.success,
                size: 56,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Linked via Bluetooth!',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Your new pillbox "$name" was successfully configured over BLE and is now online.',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context); // Close dialog
                  Navigator.pop(context); // Exit wizard
                },
                child: const Text('Back to Dashboard'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: AppColors.cardShadow,
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Icon(
              Icons.close_rounded,
              size: 16,
              color: AppColors.textPrimary,
            ),
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Bluetooth Setup',
          style: GoogleFonts.poppins(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 20, top: 18),
            child: Text(
              '${_currentStep + 1} of $_totalSteps',
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textHint,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: (_currentStep + 1) / _totalSteps,
                backgroundColor: AppColors.divider,
                color: AppColors.blue,
                minHeight: 6,
              ),
            ),
          ),
          Expanded(
            child: PageView(
              controller: _pageController,
              onPageChanged: (page) => setState(() => _currentStep = page),
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _buildStepOne(),
                _buildStepTwo(),
                _buildStepThree(),
              ],
            ),
          ),
          // Footer
          if (_currentStep != 1) // Hide standard next/back buttons on Scanning step
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: AppColors.divider)),
              ),
              child: Row(
                children: [
                  if (_currentStep > 0) ...[
                    OutlinedButton(
                      onPressed: _previousStep,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                        side: const BorderSide(color: AppColors.divider),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        'Back',
                        style: GoogleFonts.poppins(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                  ],
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _nextStep,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Text(
                        _currentStep == _totalSteps - 1 ? 'Link Pillbox' : 'Start Pairing',
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // Step 1: Power & Enable Bluetooth
  Widget _buildStepOne() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 20),
          Center(
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 180,
                  height: 180,
                  decoration: BoxDecoration(
                    color: AppColors.blue.withAlpha(12),
                    shape: BoxShape.circle,
                  ),
                ),
                Container(
                  width: 130,
                  height: 130,
                  decoration: BoxDecoration(
                    color: AppColors.blue.withAlpha(26),
                    shape: BoxShape.circle,
                  ),
                ),
                Container(
                  width: 80,
                  height: 80,
                  decoration: const BoxDecoration(
                    color: AppColors.blue,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.bluetooth_searching_rounded,
                    color: Colors.white,
                    size: 38,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 48),
          Text(
            'Turn on Bluetooth & Device',
            style: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            '1. Enable Bluetooth on your phone settings.\n2. Power on the CareDose Pillbox.\n3. Make sure the device is close to your phone.',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 15,
              color: AppColors.textSecondary,
              height: 1.8,
            ),
          ),
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F7FA),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Icon(Icons.security_rounded, color: AppColors.blue, size: 24),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    'Setup is securely encrypted using Bluetooth Low Energy protocols.',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Step 2: Bluetooth Device Scanning
  Widget _buildStepTwo() {
    return Column(
      children: [
        const SizedBox(height: 24),
        if (_isScanning) ...[
          // Radar Scanning Animation
          Center(
            child: SizedBox(
              width: 160,
              height: 160,
              child: AnimatedBuilder(
                animation: _radarController,
                builder: (context, child) {
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      // Expanding ripple 1
                      Container(
                        width: 160 * _radarController.value,
                        height: 160 * _radarController.value,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.blue.withAlpha(((1 - _radarController.value) * 255).round()),
                        ),
                      ),
                      // Inner core
                      Container(
                        width: 60,
                        height: 60,
                        decoration: const BoxDecoration(
                          color: AppColors.blue,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.bluetooth_audio_rounded,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 28),
          Text(
            'Searching for devices...',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Checking Bluetooth spectrum...',
            style: GoogleFonts.inter(color: AppColors.textSecondary, fontSize: 13),
          ),
        ] else if (_isConnecting) ...[
          const Spacer(),
          const Center(
            child: CircularProgressIndicator(color: AppColors.blue),
          ),
          const SizedBox(height: 24),
          Text(
            'Connecting to $_selectedBleDevice...',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          Text(
            'Establishing BLE Pairing bond...',
            style: GoogleFonts.inter(color: AppColors.textHint),
          ),
          const Spacer(),
        ] else ...[
          // Discovered devices list
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Found Devices',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                TextButton.icon(
                  onPressed: _startBleScan,
                  icon: const Icon(Icons.refresh_rounded, size: 16),
                  label: const Text('Rescan'),
                  style: TextButton.styleFrom(foregroundColor: AppColors.blue),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              itemCount: _discoveredDevices.length,
              itemBuilder: (context, index) {
                final device = _discoveredDevices[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F7FA),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.divider),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.blue.withAlpha(26),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.router_rounded, color: AppColors.blue, size: 24),
                    ),
                    title: Text(
                      device['name']!,
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    subtitle: Text(
                      'MAC: ${device['id']!}\nSignal: ${device['rssi']!}',
                      style: GoogleFonts.inter(fontSize: 11, color: AppColors.textSecondary),
                    ),
                    trailing: const Icon(Icons.bluetooth_connected_rounded, color: AppColors.blue),
                    onTap: () => _connectToBleDevice(device['name']!),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: OutlinedButton(
              onPressed: _previousStep,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                side: const BorderSide(color: AppColors.divider),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: Text(
                'Cancel Scanning',
                style: GoogleFonts.poppins(color: AppColors.textSecondary, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ],
    );
  }

  // Step 3: Wi-Fi setup & Name device
  Widget _buildStepThree() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Text(
              'Configure Pillbox Wi-Fi',
              style: GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              'Enter Wi-Fi details. The app will securely write these credentials to the device over Bluetooth.',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 13,
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 28),
          
          // Wi-Fi SSID
          TextField(
            controller: _wifiSsidController,
            decoration: InputDecoration(
              hintText: 'Enter Wi-Fi SSID',
              labelText: 'Wi-Fi Network (2.4 GHz)',
              floatingLabelBehavior: FloatingLabelBehavior.always,
              prefixIcon: const Icon(Icons.wifi_rounded, color: AppColors.blue),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.blue, width: 2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          
          // Wi-Fi Password
          TextField(
            controller: _wifiPasswordController,
            obscureText: true,
            decoration: InputDecoration(
              hintText: 'Enter Wi-Fi Password',
              labelText: 'Wi-Fi Password',
              floatingLabelBehavior: FloatingLabelBehavior.always,
              prefixIcon: const Icon(Icons.lock_outline_rounded, color: AppColors.blue),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.blue, width: 2),
              ),
            ),
          ),
          const SizedBox(height: 24),
          
          // Device Custom Name
          TextField(
            controller: _deviceNameController,
            decoration: InputDecoration(
              hintText: 'e.g., Kitchen Pillbox',
              labelText: 'Pillbox Nickname',
              floatingLabelBehavior: FloatingLabelBehavior.always,
              prefixIcon: const Icon(Icons.edit_outlined, color: AppColors.blue),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.blue, width: 2),
              ),
            ),
            textCapitalization: TextCapitalization.words,
          ),
        ],
      ),
    );
  }
}

// Simulated Bluetooth write dialogue progress
class _BleProvisioningProgressDialog extends StatefulWidget {
  final VoidCallback onComplete;

  const _BleProvisioningProgressDialog({required this.onComplete});

  @override
  State<_BleProvisioningProgressDialog> createState() => _BleProvisioningProgressDialogState();
}

class _BleProvisioningProgressDialogState extends State<_BleProvisioningProgressDialog> {
  int _progressStep = 0;
  Timer? _timer;
  
  final List<String> _progressMessages = [
    'Opening Bluetooth channel...',
    'Encrypting network payload...',
    'Writing Wi-Fi credentials over BLE...',
    'Pillbox validating connection...',
    'Registering on CareDose cloud...',
  ];

  @override
  void initState() {
    super.initState();
    _startSimulatedProvisioning();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startSimulatedProvisioning() {
    _timer = Timer.periodic(const Duration(milliseconds: 1000), (timer) {
      if (mounted) {
        if (_progressStep < _progressMessages.length - 1) {
          setState(() {
            _progressStep++;
          });
        } else {
          _timer?.cancel();
          widget.onComplete();
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 50,
              height: 50,
              child: CircularProgressIndicator(
                color: AppColors.blue,
                strokeWidth: 4,
              ),
            ),
            const SizedBox(height: 28),
            Text(
              'Connecting Pillbox',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _progressMessages[_progressStep],
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_progressMessages.length, (index) {
                final isActive = index <= _progressStep;
                return Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: isActive ? AppColors.blue : AppColors.divider,
                    shape: BoxShape.circle,
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
