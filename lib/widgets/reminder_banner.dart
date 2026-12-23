import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../providers/reminder_provider.dart';
import '../providers/vehicle_provider.dart';
import '../theme/app_theme.dart';

class ReminderBanner extends StatelessWidget {
  const ReminderBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final reminderProvider = context.watch<ReminderProvider>();
    final vehicles = context.watch<VehicleProvider>().vehicles;

    if (reminderProvider.isLoading) {
      return const SizedBox.shrink();
    }

    final reminders = reminderProvider.dueReminders;

    if (reminders.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(19),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(19),
          border: Border.all(
            color: AppTheme.border,
          ),
        ),
        child: const Row(
          children: [
            Icon(
              Icons.check_circle_outline,
              color: AppTheme.success,
              size: 35,
            ),
            SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Semua Terkendali!',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Belum ada pengingat servis yang jatuh tempo.',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: reminders.map((reminder) {
        final matches = vehicles.where(
          (v) => v.id == reminder.vehicleId,
        );

        final vehicleName = matches.isEmpty
            ? 'Motor tidak ditemukan'
            : matches.first.name;

        final date = DateTime.parse(reminder.reminderDate);

        final formattedDate =
            DateFormat('dd MMMM yyyy', 'id_ID').format(date);

        final today = DateTime.now();
        final isToday =
            date.year == today.year &&
            date.month == today.month &&
            date.day == today.day;

        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            color: AppTheme.accentSoft,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: AppTheme.accentBorder,
            ),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                color: AppTheme.accent,
                size: 34,
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isToday
                          ? 'Jadwal Servis Hari Ini!'
                          : 'Pengingat Servis Terlewat!',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.accentDark,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${reminder.title} • $vehicleName',
                      style: const TextStyle(fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formattedDate,
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.notifications_active,
                color: AppTheme.accent,
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}