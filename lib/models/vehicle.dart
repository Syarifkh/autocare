
class Vehicle {
  final int? id;
  final String name;
  final String brand;
  final String plateNumber;
  final int year;
  final int odometer;

  Vehicle({
    this.id,
    required this.name,
    required this.brand,
    required this.plateNumber,
    required this.year,
    required this.odometer,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'brand': brand,
      'plateNumber': plateNumber,
      'year': year,
      'odometer': odometer,
    };
  }

  factory Vehicle.fromMap(Map<String, dynamic> map) {
    return Vehicle(
      id: map['id'],
      name: map['name'],
      brand: map['brand'],
      plateNumber: map['plateNumber'],
      year: map['year'],
      odometer: map['odometer'],
    );
  }
}

