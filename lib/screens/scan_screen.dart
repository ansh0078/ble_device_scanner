import 'package:ble_device_scanner/services/permission_service.dart';
import 'package:ble_device_scanner/view_models/scan_view_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ScanScreen extends StatelessWidget {
  const ScanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ScanViewModel>();

    return Scaffold(
      appBar: AppBar(title: Text("BLE Scanner")),
      body: Column(
        children: [
          const SizedBox(height: 16),
          Text("Maximum Signal ${vm.minRssi} dBm"),
          Slider(
            min: -100,
            max: -40,
            value: vm.minRssi.toDouble(),
            onChanged: vm.setMinRssi,
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: vm.toggleScan,
            child: Text(vm.isScanning ? "Stop Scan" : "Start Scan"),
          ),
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
            
            child: 
            // vm.devices.isEmpty
            //     ? Center(child: Text('Found: ${vm.devices.length}'))
                // :
                 ListView.builder(
                    itemCount: vm.visibleDeviceList.length,
                    itemBuilder: (context, index) {
                      // final list = vm.visibleDeviceList;
                      final device = vm.visibleDeviceList[index];
                      return ListTile(
                        title: Text(device.name),
                        subtitle: Text(device.id),
                        trailing: Text('${device.rssi} dBm'),
                      );
                    }),
                  ),
          
        ],
      ),
    );
  }
}
