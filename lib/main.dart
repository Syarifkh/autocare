import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'theme/app_theme.dart';
import 'screens/main_screen.dart';
import 'providers/vehicle_provider.dart';
import 'providers/service_provider.dart';
import 'providers/reminder_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi format tanggal Indonesia
  await initializeDateFormatting('id_ID', null);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => VehicleProvider()..loadVehicles(),
        ),
        ChangeNotifierProvider(
          create: (_) => ServiceProvider()..loadServices(),
        ),
        ChangeNotifierProvider(
          create: (_) => ReminderProvider()..loadReminders(),
        ),
      ],
      child: const AutoCareApp(),
    ),
  );
}

class AutoCareApp extends StatelessWidget {
  const AutoCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AutoCare',
      theme: AppTheme.lightTheme,
      home: const MainScreen(),
    );
  }
}