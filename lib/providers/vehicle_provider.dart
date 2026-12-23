
import 'package:flutter/material.dart';

import '../models/vehicle.dart';
import '../services/database_helper.dart';

class VehicleProvider extends ChangeNotifier {
  final DatabaseHelper _database =
      DatabaseHelper.instance;

  List<Vehicle> _vehicles = [];

  bool _isLoading = false;
  String? _error;

  List<Vehicle> get vehicles => _vehicles;

  bool get isLoading => _isLoading;

  String? get error => _error;

  Future<void> loadVehicles() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _vehicles = await _database.getVehicles();
    } catch (e) {
      _error = 'Gagal mengambil data motor.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addVehicle(Vehicle vehicle) async {
    await _database.insertVehicle(vehicle);
    await loadVehicles();
  }

  Future<void> updateVehicle(Vehicle vehicle) async {
    await _database.updateVehicle(vehicle);
    await loadVehicles();
  }

  Future<void> deleteVehicle(int id) async {
    await _database.deleteVehicle(id);
    await loadVehicles();
  }
}
