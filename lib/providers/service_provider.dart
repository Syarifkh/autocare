
import 'package:flutter/material.dart';

import '../models/service.dart';
import '../services/database_helper.dart';

class ServiceProvider extends ChangeNotifier {
  final DatabaseHelper _database = DatabaseHelper.instance;

  List<Service> _services = [];
  bool _isLoading = false;
  String? _error;
  double _totalCost = 0;

  List<Service> get services => _services;

  bool get isLoading => _isLoading;

  String? get error => _error;

  double get totalCost => _totalCost;

  Future<void> loadServices() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _services = await _database.getServices();
      _totalCost = await _database.getTotalServiceCost();
    } catch (e) {
      _error = 'Gagal memuat riwayat servis.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addService(Service service) async {
    await _database.insertService(service);
    await loadServices();
  }

  Future<void> updateService(Service service) async {
    await _database.updateService(service);
    await loadServices();
  }

  Future<void> deleteService(int id) async {
    await _database.deleteService(id);
    await loadServices();
  }
}
