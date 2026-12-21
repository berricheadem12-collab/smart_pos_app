import 'package:flutter/material.dart';
import '../guards/device_startup_guard.dart';

class MainScreen extends StatefulWidget {
  final DeviceStartupGuard guard;

  const MainScreen({Key? key, required this.guard}) : super(key: key);

  @override
  _MainScreenState createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  bool _isActive = false;

  @override
  void initState() {
    super.initState();
    _checkDevice();
  }

  Future<void> _checkDevice() async {
    final isActive = await widget.guard.isDeviceActive();
    setState(() {
      _isActive = isActive;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_isActive) {
      return Scaffold(
        body: Center(
          child: Text(
            'Device not activated or blocked',
            style: TextStyle(fontSize: 20),
          ),
        ),
      );
    }
    // If active, show normal POS screen (placeholder)
    return Scaffold(
      body: Center(
        child: Text('POS Main Screen',
        style: TextStyle(fontSize: 20)),
      ),
    );
  }
}