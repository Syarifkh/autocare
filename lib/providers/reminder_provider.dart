import 'package:flutter/material.dart';

import '../models/reminder.dart';
import '../services/auto_reminder.dart';
import '../services/database_helper.dart';

class ReminderProvider extends ChangeNotifier {
  final DatabaseHelper _databaseHelper = DatabaseHelper.instance;

  List<Reminder> _reminders = [];
  bool _isLoading = false;
  String? _error;

  List<Reminder> get reminders => _reminders;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<Reminder> get activeReminders {
    return _reminders.where((reminder) => reminder.isActive).toList();
  }

  List<Reminder> get dueReminders {
    final today = DateTime.now();

    return activeReminders.where((reminder) {
      final date = DateTime.tryParse(reminder.reminderDate);
      if (date == null) return false;

      final reminderDay = DateTime(date.year, date.month, date.day);
      final todayDay = DateTime(today.year, today.month, today.day);

      // Tampilkan pengingat yang jatuh tempo atau sudah lewat.
      return !reminderDay.isAfter(todayDay);
    }).toList();
  }

  List<Reminder> get upcomingReminders {
    final today = DateTime.now();
    final limit = today.add(const Duration(days: 7));

    return activeReminders.where((reminder) {
      final date = DateTime.tryParse(reminder.reminderDate);
      if (date == null) return false;

      final reminderDay = DateTime(date.year, date.month, date.day);
      final todayDay = DateTime(today.year, today.month, today.day);
      final limitDay = DateTime(limit.year, limit.month, limit.day);

      return reminderDay.isAfter(todayDay) &&
          !reminderDay.isAfter(limitDay);
    }).toList();
  }

  Future<void> loadReminders() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _reminders = await _databaseHelper.getReminders();
    } catch (e) {
      _error = 'Gagal memuat pengingat: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addReminder(Reminder reminder) async {
    try {
      await _databaseHelper.insertReminder(reminder);
      await loadReminders();
      return true;
    } catch (e) {
      _error = 'Gagal menambahkan pengingat: $e';
      notifyListeners();
      return false;
    }
  }

  // Simpan pengingat otomatis. Pengingat otomatis lama untuk motor dan
  // jenis servis yang sama diganti, supaya tidak menumpuk.
  Future<bool> saveAutoReminder(Reminder reminder) async {
    try {
      final all = await _databaseHelper.getReminders();

      final old = all.where((r) {
        return r.vehicleId == reminder.vehicleId &&
            r.title == reminder.title &&
            r.notes.startsWith(autoReminderNote);
      }).toList();

      // Jika sudah ada pengingat otomatis yang lebih baru (misalnya
      // mencatat servis lama yang terlambat diinput), jangan ditimpa.
      final newDate = DateTime.parse(reminder.reminderDate);
      final hasNewer = old.any((r) {
        final d = DateTime.tryParse(r.reminderDate);
        return d != null && d.isAfter(newDate);
      });
      if (hasNewer) return false;

      for (final r in old) {
        if (r.id != null) {
          await _databaseHelper.deleteReminder(r.id!);
        }
      }

      await _databaseHelper.insertReminder(reminder);
      await loadReminders();
      return true;
    } catch (e) {
      _error = 'Gagal membuat pengingat otomatis: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateReminder(Reminder reminder) async {
    try {
      await _databaseHelper.updateReminder(reminder);
      await loadReminders();
      return true;
    } catch (e) {
      _error = 'Gagal mengubah pengingat: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteReminder(int id) async {
    try {
      await _databaseHelper.deleteReminder(id);
      await loadReminders();
      return true;
    } catch (e) {
      _error = 'Gagal menghapus pengingat: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> toggleReminder(Reminder reminder) async {
    if (reminder.id == null) return false;

    final updatedReminder = Reminder(
      id: reminder.id,
      vehicleId: reminder.vehicleId,
      title: reminder.title,
      reminderDate: reminder.reminderDate,
      reminderOdometer: reminder.reminderOdometer,
      notes: reminder.notes,
      isActive: !reminder.isActive,
    );

    return updateReminder(updatedReminder);
  }
}