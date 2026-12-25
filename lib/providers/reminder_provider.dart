import 'package:flutter/material.dart';

import '../models/reminder.dart';
import '../services/auto_reminder.dart';
import '../services/database_helper.dart';

class ReminderProvider extends ChangeNotifier {
  final DatabaseHelper _databaseHelper = DatabaseHelper.instance;

  List<Reminder> _reminders = [];
  bool _isLoading = false;
  String? _error;

  List<Reminder> get reminders => List.unmodifiable(_reminders);
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<Reminder> get activeReminders {
    return _reminders.where((r) => r.isActive).toList();
  }

  DateTime _dayOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  List<Reminder> get dueReminders {
    final today = _dayOnly(DateTime.now());

    return activeReminders.where((r) {
      final date = DateTime.tryParse(r.reminderDate);
      return date != null && !_dayOnly(date).isAfter(today);
    }).toList();
  }

  List<Reminder> get upcomingReminders {
    final now = DateTime.now();
    final today = _dayOnly(now);
    final limit = DateTime(now.year, now.month, now.day + 7);

    return activeReminders.where((r) {
      final date = DateTime.tryParse(r.reminderDate);
      if (date == null) return false;

      final day = _dayOnly(date);
      return day.isAfter(today) && !day.isAfter(limit);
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

  Future<bool> saveAutoReminder(Reminder reminder) async {
    try {
      final newDate = DateTime.tryParse(reminder.reminderDate);
      if (newDate == null) {
        _error = 'Tanggal pengingat tidak valid.';
        notifyListeners();
        return false;
      }

      final all = await _databaseHelper.getReminders();
      final old = all.where((r) {
        return r.vehicleId == reminder.vehicleId &&
            r.title == reminder.title &&
            r.notes.startsWith(autoReminderNote);
      }).toList();

      final hasNewer = old.any((r) {
        final date = DateTime.tryParse(r.reminderDate);
        return date != null && date.isAfter(newDate);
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