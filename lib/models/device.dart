import 'package:flutter/material.dart';

class IoTDevice {
  final String id;
  String name;
  final int compartmentCount;

  IoTDevice({
    required this.id,
    required this.name,
    this.compartmentCount = 3,
  });
}

class DeviceManager extends ChangeNotifier {
  static final DeviceManager _instance = DeviceManager._internal();
  factory DeviceManager() => _instance;
  DeviceManager._internal();

  final List<IoTDevice> devices = [
    IoTDevice(id: 'device_1', name: 'Living Room Pillbox'),
    IoTDevice(id: 'device_2', name: 'Kitchen Pillbox'),
  ];

  int _selectedDeviceIndex = 0;

  int get selectedDeviceIndex => _selectedDeviceIndex;

  IoTDevice get selectedDevice => devices[_selectedDeviceIndex];

  void selectDevice(int index) {
    if (index >= 0 && index < devices.length) {
      _selectedDeviceIndex = index;
      notifyListeners();
    }
  }

  void updateDeviceName(String id, String newName) {
    final index = devices.indexWhere((d) => d.id == id);
    if (index != -1 && newName.trim().isNotEmpty) {
      devices[index].name = newName.trim();
      notifyListeners();
    }
  }

  void addDevice(String name) {
    if (name.trim().isNotEmpty) {
      final newId = 'device_${devices.length + 1}';
      devices.add(IoTDevice(id: newId, name: name.trim()));
      notifyListeners();
    }
  }

  void deleteDevice(String id) {
    if (devices.length > 1) {
      final index = devices.indexWhere((d) => d.id == id);
      if (index != -1) {
        devices.removeAt(index);
        if (_selectedDeviceIndex >= devices.length) {
          _selectedDeviceIndex = devices.length - 1;
        }
        notifyListeners();
      }
    }
  }
}
