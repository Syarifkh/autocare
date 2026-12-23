import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../models/service.dart';
import '../models/vehicle.dart';
import '../providers/vehicle_provider.dart';
import '../providers/service_provider.dart';
import '../providers/reminder_provider.dart';
import 'auto_reminder.dart';
import '../theme/app_theme.dart';

class ServiceFormScreen extends StatefulWidget {
  final Service? service;

  const ServiceFormScreen({
    super.key,
    this.service,
  });

  @override
  State<ServiceFormScreen> createState() =>
      _ServiceFormScreenState();
}

class _ServiceFormScreenState extends State<ServiceFormScreen> {
  final formKey = GlobalKey<FormState>();

  final odometerController = TextEditingController();
  final notesController = TextEditingController();

  final List<String> serviceTypes = [
    'Ganti Oli',
    'Servis CVT',
    'Servis Rem',
    'Servis Mesin',
    'Ganti Ban',
    'Ganti Aki',
    'Servis Rutin',
    'Lainnya',
  ];

  int? selectedVehicleId;
  String? selectedType;
  DateTime selectedDate = DateTime.now();
  bool isSaving = false;

  bool get isEditing => widget.service != null;

  @override
  void initState() {
    super.initState();

    final service = widget.service;

    if (service != null) {
      selectedVehicleId = service.vehicleId;
      selectedType = service.serviceType;
      selectedDate = DateTime.parse(service.serviceDate);
      odometerController.text = service.odometer.toString();
      notesController.text = service.notes;
    }
  }

  @override
  void dispose() {
    odometerController.dispose();
    notesController.dispose();
    super.dispose();
  }

  Future<void> pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  Future<void> saveService() async {
    if (!formKey.currentState!.validate()) return;

    if (selectedVehicleId == null || selectedType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih motor dan jenis servis dahulu.'),
        ),
      );
      return;
    }

    setState(() => isSaving = true);

    try {
      final service = Service(
        id: widget.service?.id,
        vehicleId: selectedVehicleId!,
        serviceType: selectedType!,
        serviceDate: DateFormat('yyyy-MM-dd').format(selectedDate),
        odometer: int.parse(odometerController.text),
        notes: notesController.text.trim(),
      );

      final provider = context.read<ServiceProvider>();
      final reminderProvider = context.read<ReminderProvider>();

      var reminderCreated = false;

      if (isEditing) {
        await provider.updateService(service);
      } else {
        await provider.addService(service);

        // Buat pengingat servis berikutnya secara otomatis
        final autoReminder = buildAutoReminder(service);
        if (autoReminder != null) {
          reminderCreated =
              await reminderProvider.saveAutoReminder(autoReminder);
        }
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditing
                ? 'Riwayat servis diperbarui!'
                : reminderCreated
                    ? 'Servis dicatat. Pengingat berikutnya dibuat otomatis!'
                    : 'Riwayat servis berhasil ditambahkan!',
          ),
          backgroundColor: AppTheme.primary,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal menyimpan riwayat servis.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  Widget inputField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required TextInputType keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 9),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          decoration: InputDecoration(hintText: hint),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return '$label wajib diisi';
            }

            final number = num.tryParse(value);

            if (number == null || number < 0) {
              return 'Masukkan angka yang valid';
            }

            return null;
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final vehicles = context.watch<VehicleProvider>().vehicles;

    final validVehicles = vehicles.where(
      (v) => v.id != null,
    ).toList();

    if (selectedVehicleId != null &&
        !validVehicles.any((v) => v.id == selectedVehicleId)) {
      selectedVehicleId = null;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Servis' : 'Tambah Servis'),
      ),
      body: validVehicles.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(25),
                child: Text(
                  'Tambahkan data motor terlebih dahulu sebelum mencatat servis.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : Form(
              key: formKey,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const Text(
                    'Informasi Servis',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    'Pilih Motor',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 9),

                  DropdownButtonFormField<int>(
                    initialValue: selectedVehicleId,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      hintText: 'Pilih kendaraan',
                    ),
                    items: validVehicles.map((Vehicle vehicle) {
                      return DropdownMenuItem<int>(
                        value: vehicle.id,
                        child: Text('${vehicle.name} - ${vehicle.plateNumber}'),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() => selectedVehicleId = value);
                    },
                    validator: (value) =>
                        value == null ? 'Pilih motor' : null,
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    'Jenis Servis',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 9),

                  DropdownButtonFormField<String>(
                    initialValue: selectedType,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      hintText: 'Pilih jenis servis',
                    ),
                    items: serviceTypes.map((type) {
                      return DropdownMenuItem(
                        value: type,
                        child: Text(type),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() => selectedType = value);
                    },
                    validator: (value) =>
                        value == null ? 'Pilih jenis servis' : null,
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    'Tanggal Servis',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 9),

                  OutlinedButton.icon(
                    onPressed: pickDate,
                    icon: const Icon(Icons.calendar_month),
                    label: Text(
                      DateFormat('dd MMMM yyyy', 'id_ID')
                          .format(selectedDate),
                    ),
                  ),

                  const SizedBox(height: 20),

                  inputField(
                    label: 'Kilometer Saat Servis',
                    hint: 'Contoh: 15000',
                    controller: odometerController,
                    keyboardType: TextInputType.number,
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    'Catatan Tambahan',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 9),

                  TextFormField(
                    controller: notesController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: 'Tambahkan catatan servis...',
                    ),
                  ),

                  const SizedBox(height: 30),

                  SizedBox(
                    height: 54,
                    child: ElevatedButton(
                      onPressed: isSaving ? null : saveService,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        foregroundColor: Colors.white,
                      ),
                      child: isSaving
                          ? const CircularProgressIndicator(
                              color: Colors.white,
                            )
                          : Text(
                              isEditing
                                  ? 'Simpan Perubahan'
                                  : 'Simpan Riwayat Servis',
                            ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}