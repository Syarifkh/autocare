import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/vehicle_provider.dart';
import '../theme/app_theme.dart';
import '../models/vehicle.dart';
import 'vehicle_form_screen.dart';

class VehicleScreen extends StatelessWidget {
  const VehicleScreen({super.key});

  Future<void> confirmDelete(
    BuildContext context,
    Vehicle vehicle,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Kendaraan?'),
        content: Text(
          'Apakah kamu yakin ingin menghapus ${vehicle.name}?',
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, true),
            child: const Text(
              'Hapus',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      await context
          .read<VehicleProvider>()
          .deleteVehicle(vehicle.id!);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Kendaraan berhasil dihapus.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<VehicleProvider>();

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const VehicleFormScreen(),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Tambah Motor'),
      ),
      body: provider.isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : provider.error != null
              ? Center(child: Text(provider.error!))
              : provider.vehicles.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.two_wheeler_outlined,
                            size: 75,
                            color: AppTheme.primary,
                          ),
                          SizedBox(height: 15),
                          Text(
                            'Belum Ada Data Motor',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          SizedBox(height: 7),
                          Text(
                            'Tambahkan motor pertamamu.',
                            style: TextStyle(
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(
                        20, 15, 20, 90,
                      ),
                      itemCount: provider.vehicles.length,
                      itemBuilder: (context, index) {
                        final vehicle =
                            provider.vehicles[index];

                        return Container(
                          margin: const EdgeInsets.only(
                            bottom: 15,
                          ),
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppTheme.border,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding:
                                        const EdgeInsets.all(13),
                                    decoration: BoxDecoration(
                                      color: AppTheme.primarySoft,
                                      borderRadius:
                                          BorderRadius.circular(15),
                                    ),
                                    child: const Icon(
                                      Icons.two_wheeler,
                                      color: AppTheme.primary,
                                      size: 29,
                                    ),
                                  ),
                                  const SizedBox(width: 13),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          vehicle.name,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight:
                                                FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          vehicle.brand,
                                          style: const TextStyle(
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  PopupMenuButton<String>(
                                    onSelected: (value) {
                                      if (value == 'edit') {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                VehicleFormScreen(
                                              vehicle: vehicle,
                                            ),
                                          ),
                                        );
                                      }

                                      if (value == 'delete') {
                                        confirmDelete(
                                          context,
                                          vehicle,
                                        );
                                      }
                                    },
                                    itemBuilder: (_) => const [
                                      PopupMenuItem(
                                        value: 'edit',
                                        child: Text('Edit'),
                                      ),
                                      PopupMenuItem(
                                        value: 'delete',
                                        child: Text('Hapus'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),

                              const Divider(height: 25),

                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  _info(
                                    'Nomor Polisi',
                                    vehicle.plateNumber,
                                  ),
                                  _info(
                                    'Tahun',
                                    vehicle.year.toString(),
                                  ),
                                  _info(
                                    'Kilometer',
                                    '${vehicle.odometer} km',
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
    );
  }

  Widget _info(String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 10,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}