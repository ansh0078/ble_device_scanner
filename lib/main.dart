import 'package:ble_device_scanner/screens/scan_screen.dart';
import 'package:ble_device_scanner/view_models/scan_view_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ChangeNotifierProvider(
      create: (_) => ScanViewModel(),
      child: const BleApp()
    )
  );
}

class BleApp extends StatelessWidget {
  const BleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ScanScreen()
    );
  }
}
