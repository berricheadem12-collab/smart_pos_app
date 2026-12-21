import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
  // ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app/guards/device_startup_guard.dart';
import 'app/repositories/drift_device_repository.dart';
import 'app/screens/main_screen.dart';
import 'app/services/sync_service.dart';

QueryExecutor _openWindowsExecutor() {
  return LazyDatabase(() async {
    final envDir = Platform.environment['LOCALAPPDATA'];
    final root = (envDir != null && envDir.isNotEmpty) ? envDir : Directory.current.path;
    final dbDir = Directory('$root\\smart_pos_app');
    await dbDir.create(recursive: true);
    final file = File('${dbDir.path}\\smart_pos.sqlite');
    return NativeDatabase.createInBackground(file);
  });
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  const supabasePublishableKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  if (supabaseUrl.isNotEmpty && supabasePublishableKey.isNotEmpty) {
    await Supabase.initialize(url: supabaseUrl, publishableKey: supabasePublishableKey);
  }

  final db = AppDatabase(_openWindowsExecutor());
  final syncService = SyncService();
  final repo = DriftDeviceRepository(db, syncService);
  final guard = DeviceStartupGuard(repo);
  runApp(SmartPosApp(guard: guard));
}

class SmartPosApp extends StatelessWidget {
  final DeviceStartupGuard guard;
  const SmartPosApp({super.key, required this.guard});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: MainScreen(guard: guard),
    );
  }
}
