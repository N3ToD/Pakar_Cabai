import 'package:flutter/material.dart';

import 'package:diagnosa_cabai_1/constants/app_colors.dart';

class UserProfilePage extends StatelessWidget {
  const UserProfilePage({super.key});

  static const _name = 'Budi Santoso';
  static const _age = '35 tahun';
  static const _workBlock = 'Blok A-01';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgLight,
      appBar: AppBar(
        title: const Text('Profil Petani'),
        backgroundColor: AppColors.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 24,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Column(
                children: [
                  CircleAvatar(
                    radius: 48,
                    backgroundColor: Color(0xFFE8F5E9),
                    child: Icon(
                      Icons.person,
                      size: 54,
                      color: AppColors.primaryColor,
                    ),
                  ),
                  SizedBox(height: 14),
                  Text(
                    _name,
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Petani Cabai',
                    style: TextStyle(color: AppColors.lightTextColor),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Foto profil contoh',
                    style: TextStyle(fontSize: 12, color: AppColors.lightTextColor),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Detail Petani',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Column(
                children: [
                  _ProfileDetailRow(
                    icon: Icons.badge_outlined,
                    label: 'Nama',
                    value: _name,
                  ),
                  Divider(height: 1, indent: 64, endIndent: 16),
                  _ProfileDetailRow(
                    icon: Icons.cake_outlined,
                    label: 'Usia',
                    value: _age,
                  ),
                  Divider(height: 1, indent: 64, endIndent: 16),
                  _ProfileDetailRow(
                    icon: Icons.location_on_outlined,
                    label: 'Blok penempatan kerja',
                    value: _workBlock,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Data profil ini masih contoh dan dapat diganti saat data pengguna sudah tersedia.',
              style: TextStyle(
                color: AppColors.lightTextColor,
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileDetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _ProfileDetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primaryColor),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.lightTextColor,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    color: AppColors.darkTextColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
