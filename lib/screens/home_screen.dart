
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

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
    final serviceProvider = context.watch<ServiceProvider>();

    final totalVehicles = vehicleProvider.vehicles.length;
    final totalServices = serviceProvider.services.length;

    final today = DateFormat(
      'EEEE, d MMMM yyyy',
      'id_ID',
    ).format(DateTime.now());

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // HEADER DASHBOARD
          _buildHeader(today),

          const SizedBox(height: 25),

          // STATISTIK
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Ringkasan Aktivitas',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.darkText,
                ),
              ),
              Text(
                'Dashboard',
                style: TextStyle(
                  fontSize: 12,
                  color: AppTheme.secondaryText,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  title: 'Total Motor',
                  value: vehicleProvider.isLoading
                      ? '...'
                      : totalVehicles.toString(),
                  icon: Icons.two_wheeler_rounded,
                  color: AppTheme.primary,
                  background: AppTheme.primarySoft,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: _buildStatCard(
                  title: 'Total Servis',
                  value: totalServices.toString(),
                  icon: Icons.build_circle_rounded,
                  color: AppTheme.accentDark,
                  background: AppTheme.accentSoft,
                ),
              ),
            ],
          ),

          const SizedBox(height: 27),

          // INFORMASI KENDARAAN
          _buildSectionTitle(
            'Kendaraan Saya',
            'Daftar kendaraan yang terdaftar',
          ),

          const SizedBox(height: 14),

          if (vehicleProvider.isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(25),
                child: CircularProgressIndicator(),
              ),
            )
          else if (vehicleProvider.error != null)
            _buildEmptyCard(
              icon: Icons.error_outline_rounded,
              title: 'Gagal Memuat Data',
              subtitle: vehicleProvider.error!,
            )
          else if (vehicleProvider.vehicles.isEmpty)
            _buildEmptyCard(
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
                  borderRadius: BorderRadius.circular(20),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              VehicleFormScreen(vehicle: vehicle),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppTheme.border,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 55,
                            height: 55,
                            decoration: BoxDecoration(
                              color: AppTheme.primarySoft,
                              borderRadius: BorderRadius.circular(17),
                            ),
                            child: const Icon(
                              Icons.two_wheeler_rounded,
                              color: AppTheme.primary,
                              size: 29,
                            ),
                          ),

                          const SizedBox(width: 14),

                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  vehicle.name,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.darkText,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  vehicle.brand,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.secondaryText,
                                  ),
                                ),
                                const SizedBox(height: 7),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppTheme.accentSoft,
                                    borderRadius:
                                        BorderRadius.circular(7),
                                  ),
                                  child: Text(
                                    vehicle.plateNumber,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.accentDark,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 16,
                            color: AppTheme.secondaryText,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),

          const SizedBox(height: 15),

          // PENGINGAT SERVIS
          _buildSectionTitle(
            'Pengingat Servis',
            'Jangan lewatkan jadwal perawatan motor',
          ),

          const SizedBox(height: 14),

          const ReminderBanner(),

          const SizedBox(height: 25),

          // FOOTER
          Center(
            child: Column(
              children: [
                const Icon(
                  Icons.two_wheeler_rounded,
                  color: AppTheme.accent,
                  size: 25,
                ),
                const SizedBox(height: 7),
                const Text(
                  'AutoCare',
                  style: TextStyle(
                    color: AppTheme.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Your Motorcycle Partner',
                  style: TextStyle(
                    color: AppTheme.secondaryText,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // HEADER
  Widget _buildHeader(String today) {
    return Container(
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
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withValues(alpha: 0.16),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'WELCOME TO AUTOCARE',
                  style: TextStyle(
                    color: AppTheme.accentLight,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              const Icon(
                Icons.verified_user_outlined,
                color: AppTheme.accentLight,
                size: 25,
              ),
            ],
          ),

          const SizedBox(height: 23),

          const Text(
            'Rawat Motormu,\nNikmati Perjalananmu.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 25,
              height: 1.3,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            'Kelola kendaraan dan jadwal servis\nlebih mudah bersama AutoCare.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.75),
              fontSize: 13,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 22),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 13,
              vertical: 10,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.calendar_today_rounded,
                  size: 15,
                  color: AppTheme.accentLight,
                ),
                const SizedBox(width: 9),
                Flexible(
                  child: Text(
                    today,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          const Align(
            alignment: Alignment.centerRight,
            child: Icon(
              Icons.two_wheeler_rounded,
              size: 65,
              color: AppTheme.accentLight,
            ),
          ),
        ],
      ),
    );
  }

  // STATISTIC CARD
  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required Color background,
  }) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              icon,
              color: color,
              size: 23,
            ),
          ),
          const SizedBox(height: 15),
          Text(
            value,
            style: const TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.bold,
              color: AppTheme.darkText,
            ),
          ),
          const SizedBox(height: 3),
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

  // SECTION TITLE
  Widget _buildSectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
            color: AppTheme.darkText,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 12,
            color: AppTheme.secondaryText,
          ),
        ),
      ],
    );
  }

  // EMPTY CARD
  Widget _buildEmptyCard({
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
        border: Border.all(color: AppTheme.border),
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
              color: AppTheme.darkText,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppTheme.secondaryText,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
