import 'package:flutter/material.dart';

import '../models/vehicle.dart';
import '../services/database_helper.dart';

class VehicleProvider extends ChangeNotifier {
  final DatabaseHelper _database = DatabaseHelper.instance;

  List<Vehicle> _vehicles = [];

  bool _isLoading = false;
  String? _error;

  List<Vehicle> get vehicles => List.unmodifiable(_vehicles);
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadVehicles() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _vehicles = await _database.getVehicles();
    } catch (e) {
      _error = 'Gagal mengambil data kendaraan.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addVehicle(Vehicle vehicle) async {
    try {
      await _database.insertVehicle(vehicle);
      await loadVehicles();
    } catch (e) {
      _error = 'Gagal menambahkan kendaraan.';
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateVehicle(Vehicle vehicle) async {
    try {
      await _database.updateVehicle(vehicle);
      await loadVehicles();
    } catch (e) {
      _error = 'Gagal memperbarui kendaraan.';
      notifyListeners();
      rethrow;
    }
  }

  Future<void> deleteVehicle(int id) async {
    try {
      await _database.deleteVehicle(id);
      await loadVehicles();
    } catch (e) {
      _error = 'Gagal menghapus kendaraan.';
      notifyListeners();
      rethrow;
    }
  }
}