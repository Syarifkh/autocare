import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../models/reminder.dart';
import '../providers/reminder_provider.dart';
import '../providers/vehicle_provider.dart';
import '../theme/app_theme.dart';
import 'reminder_form_screen.dart';

class ReminderScreen extends StatelessWidget {
  const ReminderScreen({super.key});

  Future<void> _delete(BuildContext context, Reminder reminder) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Pengingat?'),
        content: const Text('Pengingat ini akan dihapus permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Hapus',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      await context.read<ReminderProvider>().deleteReminder(reminder.id!);
    }
  }

  void _openForm(BuildContext context, {Reminder? reminder}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReminderFormScreen(reminder: reminder),
      ),
    );
  }

  // Status berdasarkan tanggal: terlewat / hari ini / mendatang
  _Status _statusOf(Reminder reminder) {
    final date = DateTime.tryParse(reminder.reminderDate);
    if (!reminder.isActive) {
      return const _Status('Nonaktif', Colors.grey);
    }
    if (date == null) return const _Status('-', Colors.grey);

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(date.year, date.month, date.day);

    if (day.isBefore(today)) return const _Status('Terlewat', AppTheme.danger);
    if (day == today) return const _Status('Hari ini', AppTheme.accent);
    return const _Status('Mendatang', AppTheme.primary);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReminderProvider>();
    final vehicles = context.watch<VehicleProvider>().vehicles;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add_alert_outlined),
        label: const Text('Tambah Pengingat'),
      ),
      body: Builder(
        builder: (context) {
          if (provider.isLoading && provider.reminders.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null && provider.reminders.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(25),
                child: Text(
                  provider.error!,
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (provider.reminders.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.notifications_active_outlined,
                    size: 65,
                    color: AppTheme.primary,
                  ),
                  SizedBox(height: 15),
                  Text(
                    'Belum Ada Pengingat',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 7),
                  Text('Jadwal servis motormu akan muncul di sini.'),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 100),
            itemCount: provider.reminders.length,
            itemBuilder: (context, index) {
              final reminder = provider.reminders[index];
              final status = _statusOf(reminder);

              final matches = vehicles.where((v) => v.id == reminder.vehicleId);
              final vehicleName =
                  matches.isEmpty ? 'Motor tidak ditemukan' : matches.first.name;

              final date = DateTime.tryParse(reminder.reminderDate);
              final formattedDate = date == null
                  ? reminder.reminderDate
                  : DateFormat('dd MMMM yyyy', 'id_ID').format(date);

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(19),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: status.color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        Icons.notifications_active_outlined,
                        color: status.color,
                      ),
                    ),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            reminder.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            vehicleName,
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            formattedDate,
                            style: const TextStyle(
                              color: AppTheme.primary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (reminder.reminderOdometer > 0) ...[
                            const SizedBox(height: 4),
                            Text(
                              'Atau di ${NumberFormat.decimalPattern('id_ID').format(reminder.reminderOdometer)} km',
                              style: const TextStyle(
                                color: Colors.black54,
                                fontSize: 11,
                              ),
                            ),
                          ],
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: status.color.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              status.label,
                              style: TextStyle(
                                color: status.color,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      children: [
                        Switch(
                          value: reminder.isActive,
                          onChanged: (_) => context
                              .read<ReminderProvider>()
                              .toggleReminder(reminder),
                        ),
                        PopupMenuButton<String>(
                          onSelected: (value) {
                            if (value == 'edit') {
                              _openForm(context, reminder: reminder);
                            } else {
                              _delete(context, reminder);
                            }
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(value: 'edit', child: Text('Edit')),
                            PopupMenuItem(
                              value: 'delete',
                              child: Text(
                                'Hapus',
                                style: TextStyle(color: Colors.red),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _Status {
  final String label;
  final Color color;

  const _Status(this.label, this.color);
}