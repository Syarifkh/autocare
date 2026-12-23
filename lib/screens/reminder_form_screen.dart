import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../models/reminder.dart';
import '../models/vehicle.dart';
import '../providers/reminder_provider.dart';
import '../providers/vehicle_provider.dart';
import '../theme/app_theme.dart';

class ReminderFormScreen extends StatefulWidget {
  final Reminder? reminder;

  const ReminderFormScreen({
    super.key,
    this.reminder,
  });

  @override
  State<ReminderFormScreen> createState() => _ReminderFormScreenState();
}

class _ReminderFormScreenState extends State<ReminderFormScreen> {
  final formKey = GlobalKey<FormState>();

  final titleController = TextEditingController();
  final odometerController = TextEditingController();
  final notesController = TextEditingController();

  int? selectedVehicleId;
  DateTime selectedDate = DateTime.now().add(const Duration(days: 1));
  bool isSaving = false;

  bool get isEditing => widget.reminder != null;

  @override
  void initState() {
    super.initState();

    final reminder = widget.reminder;

    if (reminder != null) {
      selectedVehicleId = reminder.vehicleId;
      titleController.text = reminder.title;
      selectedDate =
          DateTime.tryParse(reminder.reminderDate) ?? selectedDate;
      if (reminder.reminderOdometer > 0) {
        odometerController.text = reminder.reminderOdometer.toString();
      }
      notesController.text = reminder.notes;
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    odometerController.dispose();
    notesController.dispose();
    super.dispose();
  }

  Future<void> pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365 * 10)),
    );

    if (picked != null) {
      setState(() => selectedDate = picked);
    }
  }

  Future<void> saveReminder() async {
    if (!formKey.currentState!.validate()) return;

    setState(() => isSaving = true);

    final provider = context.read<ReminderProvider>();

    final reminder = Reminder(
      id: widget.reminder?.id,
      vehicleId: selectedVehicleId!,
      title: titleController.text.trim(),
      reminderDate: DateFormat('yyyy-MM-dd').format(selectedDate),
      reminderOdometer: int.tryParse(odometerController.text.trim()) ?? 0,
      notes: notesController.text.trim(),
      isActive: widget.reminder?.isActive ?? true,
    );

    final success = isEditing
        ? await provider.updateReminder(reminder)
        : await provider.addReminder(reminder);

    if (!mounted) return;

    setState(() => isSaving = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? (isEditing
                  ? 'Pengingat diperbarui!'
                  : 'Pengingat berhasil ditambahkan!')
              : 'Gagal menyimpan pengingat.',
        ),
        backgroundColor: success ? AppTheme.primary : null,
      ),
    );

    if (success) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final vehicles = context
        .watch<VehicleProvider>()
        .vehicles
        .where((v) => v.id != null)
        .toList();

    if (selectedVehicleId != null &&
        !vehicles.any((v) => v.id == selectedVehicleId)) {
      selectedVehicleId = null;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Pengingat' : 'Tambah Pengingat'),
      ),
      body: vehicles.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(25),
                child: Text(
                  'Tambahkan data motor terlebih dahulu sebelum membuat pengingat.',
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
                    'Informasi Pengingat',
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
                    items: vehicles.map((Vehicle vehicle) {
                      return DropdownMenuItem<int>(
                        value: vehicle.id,
                        child: Text('${vehicle.name} - ${vehicle.plateNumber}'),
                      );
                    }).toList(),
                    onChanged: (value) =>
                        setState(() => selectedVehicleId = value),
                    validator: (value) =>
                        value == null ? 'Pilih motor' : null,
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Judul Pengingat',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 9),
                  TextFormField(
                    controller: titleController,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      hintText: 'Contoh: Ganti oli mesin',
                    ),
                    validator: (value) =>
                        value == null || value.trim().isEmpty
                            ? 'Judul wajib diisi'
                            : null,
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Tanggal Pengingat',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 9),
                  OutlinedButton.icon(
                    onPressed: pickDate,
                    icon: const Icon(Icons.calendar_month),
                    label: Text(
                      DateFormat('dd MMMM yyyy', 'id_ID').format(selectedDate),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Kilometer Pengingat (opsional)',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 9),
                  TextFormField(
                    controller: odometerController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      hintText: 'Contoh: 20000',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) return null;
                      final number = int.tryParse(value.trim());
                      if (number == null || number < 0) {
                        return 'Masukkan angka yang valid';
                      }
                      return null;
                    },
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
                      hintText: 'Tambahkan catatan...',
                    ),
                  ),
                  const SizedBox(height: 30),
                  SizedBox(
                    height: 54,
                    child: ElevatedButton(
                      onPressed: isSaving ? null : saveReminder,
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
                                  : 'Simpan Pengingat',
                            ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}