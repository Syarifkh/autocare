import 'package:flutter_test/flutter_test.dart';
import 'package:autocare/models/reminder.dart';

void main() {
  test('Reminder toMap dan fromMap konsisten', () {
    final reminder = Reminder(
      id: 1,
      vehicleId: 2,
      title: 'Ganti oli',
      reminderDate: '2026-12-20',
      reminderOdometer: 20000,
      notes: 'Catatan',
    );

    final result = Reminder.fromMap(reminder.toMap());

    expect(result.title, 'Ganti oli');
    expect(result.vehicleId, 2);
    expect(result.isActive, true);
  });
}