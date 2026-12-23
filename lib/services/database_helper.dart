
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import '../models/vehicle.dart';
import '../models/service.dart';
import '../models/reminder.dart';

class DatabaseHelper {
  static final DatabaseHelper instance =
      DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('autocare.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return openDatabase(
      path,
      version: 3,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await _createTables(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await _createServiceTable(db);
        }

        if (oldVersion < 3) {
          await _createReminderTable(db);
        }
      },
    );
  }

  Future<void> _createTables(Database db) async {
    await db.execute('''
      CREATE TABLE vehicles (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        brand TEXT NOT NULL,
        plateNumber TEXT NOT NULL,
        year INTEGER NOT NULL,
        odometer INTEGER NOT NULL
      )
    ''');

    await _createServiceTable(db);
    await _createReminderTable(db);
  }

  Future<void> _createServiceTable(Database db) async {
    await db.execute('''
      CREATE TABLE services (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        vehicleId INTEGER NOT NULL,
        serviceType TEXT NOT NULL,
        serviceDate TEXT NOT NULL,
        odometer INTEGER NOT NULL,
        cost REAL NOT NULL,
        notes TEXT NOT NULL,
        FOREIGN KEY (vehicleId)
          REFERENCES vehicles(id)
          ON DELETE CASCADE
      )
    ''');
  }

  // ================= REMINDER TABLE =================

  Future<void> _createReminderTable(Database db) async {
    await db.execute('''
      CREATE TABLE reminders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        vehicleId INTEGER NOT NULL,
        title TEXT NOT NULL,
        reminderDate TEXT NOT NULL,
        reminderOdometer INTEGER NOT NULL,
        notes TEXT NOT NULL,
        isActive INTEGER NOT NULL DEFAULT 1,
        FOREIGN KEY (vehicleId)
          REFERENCES vehicles(id)
          ON DELETE CASCADE
      )
    ''');
  }

  // ================= VEHICLE CRUD =================

  Future<int> insertVehicle(Vehicle vehicle) async {
    final db = await database;

    return db.insert('vehicles', vehicle.toMap());
  }

  Future<List<Vehicle>> getVehicles() async {
    final db = await database;

    final result = await db.query(
      'vehicles',
      orderBy: 'id DESC',
    );

    return result.map((e) => Vehicle.fromMap(e)).toList();
  }

  Future<int> updateVehicle(Vehicle vehicle) async {
    final db = await database;

    return db.update(
      'vehicles',
      vehicle.toMap(),
      where: 'id = ?',
      whereArgs: [vehicle.id],
    );
  }

  Future<int> deleteVehicle(int id) async {
    final db = await database;

    return db.delete(
      'vehicles',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ================= SERVICE CRUD =================

  Future<int> insertService(Service service) async {
    final db = await database;

    return db.insert('services', service.toMap());
  }

  Future<List<Service>> getServices() async {
    final db = await database;

    final result = await db.query(
      'services',
      orderBy: 'serviceDate DESC',
    );

    return result.map((e) => Service.fromMap(e)).toList();
  }

  Future<int> updateService(Service service) async {
    final db = await database;

    return db.update(
      'services',
      service.toMap(),
      where: 'id = ?',
      whereArgs: [service.id],
    );
  }

  Future<int> deleteService(int id) async {
    final db = await database;

    return db.delete(
      'services',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<double> getTotalServiceCost() async {
    final db = await database;

    final result = await db.rawQuery(
      'SELECT SUM(cost) as total FROM services',
    );

    return (result.first['total'] as num?)?.toDouble() ?? 0;
  }

  // ================= REMINDER CRUD =================

  Future<int> insertReminder(Reminder reminder) async {
    final db = await database;

    return db.insert(
      'reminders',
      reminder.toMap(),
    );
  }

  Future<List<Reminder>> getReminders() async {
    final db = await database;

    final result = await db.query(
      'reminders',
      orderBy: 'reminderDate ASC',
    );

    return result.map((e) => Reminder.fromMap(e)).toList();
  }

  Future<List<Reminder>> getActiveReminders() async {
    final db = await database;

    final result = await db.query(
      'reminders',
      where: 'isActive = ?',
      whereArgs: [1],
      orderBy: 'reminderDate ASC',
    );

    return result.map((e) => Reminder.fromMap(e)).toList();
  }

  Future<int> updateReminder(Reminder reminder) async {
    final db = await database;

    return db.update(
      'reminders',
      reminder.toMap(),
      where: 'id = ?',
      whereArgs: [reminder.id],
    );
  }

  Future<int> deleteReminder(int id) async {
    final db = await database;

    return db.delete(
      'reminders',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
