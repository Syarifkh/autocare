
class Reminder {
  final int? id;
  final int vehicleId;
  final String title;
  final String reminderDate;
  final int reminderOdometer;
  final String notes;
  final bool isActive;

  Reminder({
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
      id: map['id'] as int?,
      vehicleId: map['vehicleId'] as int,
      title: map['title'] as String,
      reminderDate: map['reminderDate'] as String,
      reminderOdometer: map['reminderOdometer'] as int,
      notes: map['notes'] as String,
      isActive: (map['isActive'] as int) == 1,
    );
  }
}
