
class Reminder {
  final int? id;
  final int vehicleId;
  final String title;
  final String reminderDate;
  final int reminderOdometer;
  final String notes;
  final bool isActive;

  const Reminder({
    this.id,
    required this.vehicleId,
    required this.title,
    required this.reminderDate,
    required this.reminderOdometer,
    required this.notes,
    this.isActive = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'vehicleId': vehicleId,
      'title': title,
      'reminderDate': reminderDate,
      'reminderOdometer': reminderOdometer,
      'notes': notes,
      'isActive': isActive ? 1 : 0,
    };
  }

  factory Reminder.fromMap(Map<String, dynamic> map) {
    return Reminder(
      id: (map['id'] as num?)?.toInt(),
      vehicleId: (map['vehicleId'] as num).toInt(),
      title: map['title'] as String,
      reminderDate: map['reminderDate'] as String,
      reminderOdometer: (map['reminderOdometer'] as num).toInt(),
      notes: map['notes'] as String,
      isActive: map['isActive'] == 1,
    );
  }
}
