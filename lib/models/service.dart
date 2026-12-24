
class Service {
  final int? id;
  final int vehicleId;
  final String serviceType;
  final String serviceDate;
  final int odometer;
  final double cost;
  final String notes;

  const Service({
    this.id,
    required this.vehicleId,
    required this.serviceType,
    required this.serviceDate,
    required this.odometer,
    this.cost = 0,
    required this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'vehicleId': vehicleId,
      'serviceType': serviceType,
      'serviceDate': serviceDate,
      'odometer': odometer,
      'cost': cost,
      'notes': notes,
    };
  }

  factory Service.fromMap(Map<String, dynamic> map) {
    return Service(
      id: (map['id'] as num?)?.toInt(),
      vehicleId: (map['vehicleId'] as num).toInt(),
      serviceType: map['serviceType'] as String,
      serviceDate: map['serviceDate'] as String,
      odometer: (map['odometer'] as num).toInt(),
      cost: (map['cost'] as num).toDouble(),
      notes: map['notes'] as String,
    );
  }
}
