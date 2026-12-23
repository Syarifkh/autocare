import 'package:intl/intl.dart';

import '../models/reminder.dart';
import '../models/service.dart';

// Penanda agar pengingat otomatis bisa dikenali dan diganti
// saat servis jenis yang sama dicatat lagi.
const String autoReminderNote = 'Otomatis dari riwayat servis';

class ServiceInterval {
  final int months; // jarak waktu ke servis berikutnya
  final int km; // jarak kilometer ke servis berikutnya (0 = tanpa km)

  const ServiceInterval(this.months, this.km);
}

// Ubah angka di sini sesuai buku manual motor kamu.
// Jenis "Lainnya" sengaja tidak ada, jadi tidak dibuatkan pengingat.
const Map<String, ServiceInterval> serviceIntervals = {
  'Ganti Oli': ServiceInterval(2, 2000),
  'Servis CVT': ServiceInterval(6, 8000),
  'Servis Rem': ServiceInterval(6, 10000),
  'Servis Mesin': ServiceInterval(6, 10000),
  'Ganti Ban': ServiceInterval(24, 20000),
  'Ganti Aki': ServiceInterval(24, 0),
  'Servis Rutin': ServiceInterval(3, 3000),
};

DateTime _addMonths(DateTime date, int months) {
  final totalMonths = date.month - 1 + months;
  final year = date.year + totalMonths ~/ 12;
  final month = totalMonths % 12 + 1;

  // Hari terakhir di bulan tujuan (mencegah 31 Jan + 1 bulan jadi Maret)
  final lastDay = DateTime(year, month + 1, 0).day;
  final day = date.day > lastDay ? lastDay : date.day;

  return DateTime(year, month, day);
}

// Membuat pengingat servis berikutnya dari catatan servis.
// Mengembalikan null jika jenis servisnya tidak punya aturan interval.
Reminder? buildAutoReminder(Service service) {
  final interval = serviceIntervals[service.serviceType];
  if (interval == null) return null;

  final serviceDate = DateTime.tryParse(service.serviceDate);
  if (serviceDate == null) return null;

  final nextDate = _addMonths(serviceDate, interval.months);
  final nextKm = interval.km > 0 ? service.odometer + interval.km : 0;

  final parts = <String>['${interval.months} bulan'];
  if (interval.km > 0) parts.add('${interval.km} km');

  return Reminder(
    vehicleId: service.vehicleId,
    title: service.serviceType,
    reminderDate: DateFormat('yyyy-MM-dd').format(nextDate),
    reminderOdometer: nextKm,
    notes: '$autoReminderNote (${parts.join(' / ')})',
  );
}