import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../theme/app_theme.dart';
import '../providers/vehicle_provider.dart';
import '../providers/service_provider.dart';
import '../widgets/reminder_banner.dart';
import 'vehicle_form_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vehicleProvider = context.watch<VehicleProvider>();

    final totalVehicles = vehicleProvider.vehicles.length;
    final totalServices = context.watch<ServiceProvider>().services.length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // HEADER
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(23),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  AppTheme.primary,
                  AppTheme.primaryLight,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'WELCOME TO AUTOCARE',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                      ),
                    ),
                    Icon(
                      Icons.verified_user_outlined,
                      color: AppTheme.accentLight,
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                const Text(
                  'Rawat Motormu,\nNikmati Perjalananmu.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    height: 1.3,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                const Text(
                  'Kelola kendaraan dan jadwal servis\nlebih mudah bersama AutoCare.',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 15),

                Align(
                  alignment: Alignment.centerRight,
                  child: Icon(
                    Icons.two_wheeler,
                    size: 75,
                    color: AppTheme.accentLight,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 27),

          // SUMMARY TITLE
          const Text(
            'Ringkasan Kendaraan',
            style: TextStyle(
              color: AppTheme.darkText,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 15),

          // SUMMARY CARDS
          Row(
            children: [
              Expanded(
                child: _summaryCard(
                  icon: Icons.two_wheeler,
                  title: 'Total Motor',
                  value: vehicleProvider.isLoading
                      ? '...'
                      : totalVehicles.toString(),
                  color: AppTheme.primary,
                  background: AppTheme.primarySoft,
                ),
              ),

              const SizedBox(width: 13),

              Expanded(
                child: _summaryCard(
                  icon: Icons.build_circle_outlined,
                  title: 'Total Servis',
                  value: totalServices.toString(),
                  color: AppTheme.accent,
                  background: AppTheme.accentSoft,
                ),
              ),
            ],
          ),

          const SizedBox(height: 27),

          // QUICK INFORMATION
          const Text(
            'Informasi Kendaraan',
            style: TextStyle(
              color: AppTheme.darkText,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 15),

          if (vehicleProvider.isLoading)
            const Center(
              child: CircularProgressIndicator(),
            )
          else if (vehicleProvider.error != null)
            _emptyCard(
              icon: Icons.error_outline,
              title: 'Gagal Memuat Data',
              subtitle: vehicleProvider.error!,
            )
          else if (vehicleProvider.vehicles.isEmpty)
            _emptyCard(
              icon: Icons.garage_outlined,
              title: 'Belum Ada Kendaraan',
              subtitle:
                  'Tambahkan motor pertamamu melalui menu Motor.',
            )
          else
            ...vehicleProvider.vehicles.take(3).map((vehicle) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(19),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(19),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => VehicleFormScreen(vehicle: vehicle),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(17),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(19),
                        border: Border.all(
                          color: AppTheme.border,
                        ),
                      ),
                      child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: AppTheme.primarySoft,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const Icon(
                        Icons.two_wheeler,
                        size: 29,
                        color: AppTheme.primary,
                      ),
                    ),

                    const SizedBox(width: 14),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            vehicle.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),

                          const SizedBox(height: 4),

                          Text(
                            vehicle.brand,
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),

                          const SizedBox(height: 4),

                          Text(
                            vehicle.plateNumber,
                            style: const TextStyle(
                              color: AppTheme.primary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const Icon(
                      Icons.arrow_forward_ios,
                      size: 15,
                      color: Colors.grey,
                    ),
                  ],
                ),
                    ),
                  ),
                ),
              );
            }),

          const SizedBox(height: 15),

          // REMINDER CARD
          const Text(
            'Pengingat Servis',
            style: TextStyle(
              color: AppTheme.darkText,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 15),

          // Tampil langsung di halaman saat aplikasi dibuka (bukan pop up)
          const ReminderBanner(),

          const SizedBox(height: 25),

          // FOOTER
          const Center(
            child: Text(
              'AutoCare • Your Motorcycle Partner',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 11,
              ),
            ),
          ),

          const SizedBox(height: 15),
        ],
      ),
    );
  }

  // SUMMARY CARD
  Widget _summaryCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
    required Color background,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppTheme.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              icon,
              color: color,
              size: 25,
            ),
          ),

          const SizedBox(height: 15),

          Text(
            value,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: AppTheme.darkText,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.secondaryText,
            ),
          ),
        ],
      ),
    );
  }

  // EMPTY CARD
  Widget _emptyCard({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(23),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppTheme.border,
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            size: 43,
            color: AppTheme.primary,
          ),

          const SizedBox(height: 12),

          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),

          const SizedBox(height: 7),

          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}