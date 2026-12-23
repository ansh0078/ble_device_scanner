import 'package:ble_device_scanner/view_models/device_view_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class DeviceScreen extends StatelessWidget {
  const DeviceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DeviceViewModel>();

    return Scaffold(
      appBar: AppBar(title: Text("Device Connection")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text('Device ID: ${vm.deviceId}'),
            const SizedBox(height: 16),

            Text(
              'Status: ${vm.state.name.toUpperCase()}',
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 24),

            if (vm.state == LinkState.disconnected ||
                vm.state == LinkState.failed)
              FilledButton(
                onPressed: vm.isBusy ? null : vm.connect,
                child: const Text('Connect'),
              ),

            if (vm.state == LinkState.connecting)
              const CircularProgressIndicator(),

            if (vm.state == LinkState.discovering ||
                vm.state == LinkState.ready)
              FilledButton(
                onPressed: vm.isBusy ? null : vm.disconnect,
                child: const Text('Disconnect'),
              ),
          ],
        ),
      ),
    );
  }
}
