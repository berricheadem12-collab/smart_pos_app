import 'package:flutter/material.dart';
import '../guards/device_startup_guard.dart';

class MainScreen extends StatefulWidget {
final DeviceStartupGuard guard;

const MainScreen({super.key, required this.guard});

@override
State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
bool _isLoading = true;
bool _isActive = false;
String? _error;

@override
void initState() {
super.initState();
_checkDevice();
}

Future<void> _checkDevice() async {
setState(() {
  _isLoading = true;
  _error = null;
});
try {
  final isActive = await widget.guard.isDeviceActive();
  if (!mounted) return;
  setState(() {
    _isActive = isActive;
    _isLoading = false;
  });
} catch (e) {
  if (!mounted) return;
  setState(() {
    _error = e.toString();
    _isLoading = false;
  });
}
}

@override
Widget build(BuildContext context) {
if (_isLoading) {
  return const Scaffold(
    body: Center(child: CircularProgressIndicator()),
  );
}

if (_error != null) {
  return Scaffold(
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Startup check failed', style: TextStyle(fontSize: 20)),
          const SizedBox(height: 8),
          Text(_error!, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _checkDevice,
            child: const Text('Retry'),
          ),
        ],
      ),
    ),
  );
}

if (!_isActive) {
  return Scaffold(
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Device not activated or blocked', style: TextStyle(fontSize: 20)),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _checkDevice,
            child: const Text('Recheck'),
          ),
        ],
      ),
    ),
  );
}

return Scaffold(
  appBar: AppBar(
    title: const Text('Smart POS'),
    actions: [
      IconButton(
        onPressed: _checkDevice,
        icon: const Icon(Icons.refresh),
        tooltip: 'Recheck device',
      ),
    ],
  ),
  body: Padding(
    padding: const EdgeInsets.all(24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('POS Main Screen', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        const Text('Device status: Active (local Drift DB ready)'),
        const SizedBox(height: 24),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: const [
            Chip(label: Text('Sales Register')),
            Chip(label: Text('Products')),
            Chip(label: Text('Receipts')),
            Chip(label: Text('Sync Queue')),
          ],
        ),
      ],
    ),
  ),
);
}
}
