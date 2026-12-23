import 'package:ble_device_scanner/screens/device_screen.dart';
import 'package:ble_device_scanner/services/permission_service.dart';
import 'package:ble_device_scanner/view_models/device_view_model.dart';
import 'package:ble_device_scanner/view_models/scan_view_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ScanScreen extends StatelessWidget {
  const ScanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ScanViewModel>();
    final devices = vm.visibleDeviceList;

    return Scaffold(
      appBar: AppBar(title: Text("BLE Scanner")),
      body: Column(
        children: [
          const SizedBox(height: 16),
          Text("Maximum Signal ${vm.minRssi} dBm"),
          Slider(
            min: -100,
            max: -40,
            divisions: 60,
            value: vm.minRssi.toDouble(),
            onChanged: vm.setMinRssi,
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: vm.isBusy ? null : vm.toggleScan,
            child: Text(vm.isScanning ? "Stop Scan" : "Start Scan"),
          ),
          if (vm.bluetoohOff)
            const Text('Bluetooth is turned off. Please enable Bluetooth.'),
          if (vm.permission == BlePermission.denied)
            const Text(
              'Bluetooth permission is needed. Tap start scan to try again.',
            ),
          if (vm.permission == BlePermission.permanentlyDenied) ...[
            const Text(
              "permission is blocked. Alow it in setting, thenscan again.",
            ),
            TextButton(
              onPressed: vm.openSettings,
              child: const Text("Open Settings"),
            ),
          ],
          const SizedBox(height: 16),

          Expanded(
            child: devices.isEmpty
                ? const Center(child: Text('No devices found'))
                : ListView.builder(
                    itemCount: devices.length,
                    itemBuilder: (context, index) {
                      final device = devices[index];

                      return InkWell(
                        onTap: () async {
                          if (vm.isScanning) await vm.stopScan();
                          if (!context.mounted) return;
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ChangeNotifierProvider(
                                create: (_) =>
                                    DeviceViewModel(deviceId: device.id)
                                      ..connect(),
                                child: const DeviceScreen(),
                              ),
                            ),
                          );
                        },
                        child: ListTile(
                          title: Text(device.name),
                          subtitle: Text(device.id),
                          trailing: Text('${device.rssi} dBm'),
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
