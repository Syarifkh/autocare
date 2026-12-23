class Service {
  final int? id;
  final int vehicleId;
  final String serviceType;
  final String serviceDate;
  final int odometer;
  final double cost;
  final String notes;

  Service({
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
      id: map['id'] as int?,
      vehicleId: map['vehicleId'] as int,
      serviceType: map['serviceType'] as String,
      serviceDate: map['serviceDate'] as String,
      odometer: map['odometer'] as int,
      cost: (map['cost'] as num).toDouble(),
      notes: map['notes'] as String,
    );
  }
}