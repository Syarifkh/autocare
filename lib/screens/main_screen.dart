
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/reminder_provider.dart';
import 'home_screen.dart';
import 'vehicle_screen.dart';
import 'service_screen.dart';
import 'reminder_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen>
    with WidgetsBindingObserver {
  int _selectedIndex = 0;

  final List<Widget> _pages = const [
    HomeScreen(),
    VehicleScreen(),
    ServiceScreen(),
    ReminderScreen(),
  ];

  final List<String> _titles = const [
    'AutoCare',
    'Motor Saya',
    'Riwayat Servis',
    'Pengingat',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Memuat ulang pengingat ketika aplikasi kembali aktif.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      context.read<ReminderProvider>().loadReminders();
    }
  }

  void _changePage(int index) {
    if (index == _selectedIndex) return;

    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final dueCount =
        context.watch<ReminderProvider>().dueReminders.length;

    final badgeLabel = dueCount > 99 ? '99+' : '$dueCount';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _titles[_selectedIndex],
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _changePage,
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          const NavigationDestination(
            icon: Icon(Icons.two_wheeler_outlined),
            selectedIcon: Icon(Icons.two_wheeler),
            label: 'Motor',
          ),
          const NavigationDestination(
            icon: Icon(Icons.history),
            label: 'Servis',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: dueCount > 0,
              label: Text(badgeLabel),
              child: const Icon(Icons.notifications_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: dueCount > 0,
              label: Text(badgeLabel),
              child: const Icon(Icons.notifications),
            ),
            label: 'Pengingat',
          ),
        ],
      ),
    );
  }
}
