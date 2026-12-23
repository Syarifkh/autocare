import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/vehicle.dart';
import '../providers/vehicle_provider.dart';
import '../theme/app_theme.dart';

class VehicleFormScreen extends StatefulWidget {
  final Vehicle? vehicle;

  const VehicleFormScreen({
    super.key,
    this.vehicle,
  });

  @override
  State<VehicleFormScreen> createState() =>
      _VehicleFormScreenState();
}

class _VehicleFormScreenState
    extends State<VehicleFormScreen> {
  final formKey = GlobalKey<FormState>();

  late TextEditingController nameController;
  late TextEditingController brandController;
  late TextEditingController plateController;
  late TextEditingController yearController;
  late TextEditingController odometerController;

  bool isSaving = false;

  bool get isEditing => widget.vehicle != null;

  @override
  void initState() {
    super.initState();

    final vehicle = widget.vehicle;

    nameController = TextEditingController(
      text: vehicle?.name ?? '',
    );

    brandController = TextEditingController(
      text: vehicle?.brand ?? '',
    );

    plateController = TextEditingController(
      text: vehicle?.plateNumber ?? '',
    );

    yearController = TextEditingController(
      text: vehicle?.year.toString() ?? '',
    );

    odometerController = TextEditingController(
      text: vehicle?.odometer.toString() ?? '',
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    brandController.dispose();
    plateController.dispose();
    yearController.dispose();
    odometerController.dispose();
    super.dispose();
  }

  Future<void> saveVehicle() async {
    if (!formKey.currentState!.validate()) return;

    setState(() => isSaving = true);

    try {
      final vehicle = Vehicle(
        id: widget.vehicle?.id,
        name: nameController.text.trim(),
        brand: brandController.text.trim(),
        plateNumber: plateController.text.trim().toUpperCase(),
        year: int.parse(yearController.text),
        odometer: int.parse(odometerController.text),
      );

      final provider = context.read<VehicleProvider>();

      if (isEditing) {
        await provider.updateVehicle(vehicle);
      } else {
        await provider.addVehicle(vehicle);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditing
                ? 'Data motor berhasil diperbarui!'
                : 'Motor berhasil ditambahkan!',
          ),
          backgroundColor: AppTheme.primary,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal menyimpan data motor.'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  Widget buildField({
    required String label,
    required String hint,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 9),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: hint,
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return '$label wajib diisi';
            }

            if (keyboardType == TextInputType.number) {
              final number = int.tryParse(value);

              if (number == null || number < 0) {
                return 'Masukkan angka yang valid';
              }
            }

            return null;
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? 'Edit Motor' : 'Tambah Motor',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(22),
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    AppTheme.primary,
                    Color(0xFF4F8DF7),
                  ],
                ),
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.two_wheeler,
                    color: Colors.white,
                    size: 45,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Informasi Kendaraan',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Lengkapi informasi motor milikmu.',
                    style: TextStyle(
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            buildField(
              label: 'Nama Motor',
              hint: 'Contoh: Vario 160',
              controller: nameController,
            ),

            const SizedBox(height: 18),

            buildField(
              label: 'Merek Motor',
              hint: 'Contoh: Honda',
              controller: brandController,
            ),

            const SizedBox(height: 18),

            buildField(
              label: 'Nomor Polisi',
              hint: 'Contoh: BH 1234 AB',
              controller: plateController,
            ),

            const SizedBox(height: 18),

            buildField(
              label: 'Tahun Kendaraan',
              hint: 'Contoh: 2023',
              controller: yearController,
              keyboardType: TextInputType.number,
            ),

            const SizedBox(height: 18),

            buildField(
              label: 'Kilometer Kendaraan',
              hint: 'Contoh: 12500',
              controller: odometerController,
              keyboardType: TextInputType.number,
            ),

            const SizedBox(height: 28),

            SizedBox(
              height: 54,
              child: ElevatedButton(
                onPressed: isSaving ? null : saveVehicle,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: isSaving
                    ? const CircularProgressIndicator(
                        color: Colors.white,
                      )
                    : Text(
                        isEditing
                            ? 'Simpan Perubahan'
                            : 'Simpan Kendaraan',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}