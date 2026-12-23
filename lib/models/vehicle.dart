
class Vehicle {
  final int? id;
  final String name;
  final String brand;
  final String plateNumber;
  final int year;
  final int odometer;

  const Vehicle({
    this.id,
    required this.name,
    required this.brand,
    required this.plateNumber,
    required this.year,
    required this.odometer,
  });

  // Mengubah objek kendaraan menjadi Map untuk database.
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

  // Mengubah data Map dari database menjadi objek Vehicle.
  factory Vehicle.fromMap(Map<String, dynamic> map) {
    return Vehicle(
      id: map['id'] == null
          ? null
          : (map['id'] as num).toInt(),
      name: map['name'] as String,
      brand: map['brand'] as String,
      plateNumber: map['plateNumber'] as String,
      year: (map['year'] as num).toInt(),
      odometer: (map['odometer'] as num).toInt(),
    );
  }
}
