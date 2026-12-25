import 'package:flutter/material.dart';

import '../models/service.dart';
import '../services/database_helper.dart';

class ServiceProvider extends ChangeNotifier {
  final DatabaseHelper _database = DatabaseHelper.instance;

  List<Service> _services = [];
  bool _isLoading = false;
  String? _error;
  double _totalCost = 0;

  List<Service> get services => List.unmodifiable(_services);
  bool get isLoading => _isLoading;
  String? get error => _error;
  double get totalCost => _totalCost;

  Future<void> loadServices() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final services = await _database.getServices();
      final totalCost = await _database.getTotalServiceCost();

      _services = services;
      _totalCost = totalCost;
    } catch (e) {
      _error = 'Gagal memuat riwayat servis.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addService(Service service) async {
    try {
      await _database.insertService(service);
      await loadServices();
    } catch (e) {
      _error = 'Gagal menambahkan data servis.';
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateService(Service service) async {
    try {
      await _database.updateService(service);
      await loadServices();
    } catch (e) {
      _error = 'Gagal memperbarui data servis.';
      notifyListeners();
      rethrow;
    }
  }

  Future<void> deleteService(int id) async {
    try {
      await _database.deleteService(id);
      await loadServices();
    } catch (e) {
      _error = 'Gagal menghapus data servis.';
      notifyListeners();
      rethrow;
    }
  }
}