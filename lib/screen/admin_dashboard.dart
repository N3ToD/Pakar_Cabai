import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:diagnosa_cabai_1/constants/api_config.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:diagnosa_cabai_1/auth/login_admin.dart';

import 'admin/admin_berita.dart';
import 'admin/admin_info_wawasan.dart';
import 'admin/admin_kiat_pertanian.dart';
import 'admin/admin_log.dart';
import 'admin/admin_solusi_masalah.dart';
import 'admin/admin_create_account.dart';

const _navy = Color(0xFF1B2250);
const _red = Color(0xFFE02B2B);
const _grey = Color(0xFF8A8F9C);
const _bg = Color(0xFFF3F4FA);
const _image = 'assets/img/cabai_bg.jpeg';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _index = 0;
  int _petaniCount = 0;
  int _deteksiCount = 0;
  DetectionLog? _latestLog;
  bool _isLoadingData = true;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    try {
      final response = await http
          .get(apiUri('admin_data.php'))
          .timeout(const Duration(seconds: 20));
      final decoded = jsonDecode(response.body);
      if (response.statusCode != 200 ||
          decoded is! Map<String, dynamic> ||
          decoded['status'] != 'success') {
        throw Exception(
          decoded is Map ? decoded['message'] : 'Gagal memuat dashboard.',
        );
      }

      DetectionLog? latest;
      final logs = decoded['logs'];
      if (logs is List && logs.isNotEmpty) {
        final item = logs.first;
        if (item is Map) {
          latest = DetectionLog(
            name: item['name']?.toString() ?? '-',
            disease: item['disease']?.toString() ?? '-',
            confidence: (item['confidence'] as num?)?.toInt() ?? 0,
            note: item['note']?.toString() ?? '-',
          );
        }
      }

      if (!mounted) return;
      setState(() {
        _petaniCount = (decoded['petani_count'] as num?)?.toInt() ?? 0;
        _deteksiCount = (decoded['deteksi_count'] as num?)?.toInt() ?? 0;
        _latestLog = latest;
        _isLoadingData = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoadingData = false);
    }
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('id_user');
    await prefs.remove('role_user');
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => const AdminLoginScreen(isRegister: false),
      ),
      (route) => false,
    );
  }

  Future<void> _createAdminAccount() async {
    final prefs = await SharedPreferences.getInstance();
    final adminId = prefs.getInt('id_user');
    if (prefs.getString('role_user') != 'admin' ||
        adminId == null ||
        adminId <= 0) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sesi admin tidak valid. Silakan login kembali.'),
        ),
      );
      return;
    }
    if (!mounted) return;

    final created = await showDialog<bool>(
      context: context,
      builder: (context) => AdminCreateAccountDialog(adminId: adminId),
    );
    if (created == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Akun admin berhasil dibuat.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: Column(
        children: [
          _header(),
          Expanded(
            child: switch (_index) {
              0 => _HomeTab(
                petaniCount: _petaniCount,
                deteksiCount: _deteksiCount,
                latestLog: _latestLog,
                isLoading: _isLoadingData,
                onRefresh: _loadDashboardData,
              ),
              1 => const AdminLogPage(),
              _ => const AdminBeritaPage(),
            },
          ),
        ],
      ),
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          backgroundColor: Colors.white,
          indicatorColor: const Color(0xFFFDEBEB),
          iconTheme: WidgetStateProperty.resolveWith(
            (states) => IconThemeData(
              color: states.contains(WidgetState.selected) ? _red : _grey,
            ),
          ),
          labelTextStyle: WidgetStateProperty.resolveWith(
            (states) => TextStyle(
              fontSize: 10,
              color: states.contains(WidgetState.selected) ? _red : _grey,
            ),
          ),
        ),
        child: NavigationBar(
          height: 64,
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Beranda',
            ),
            NavigationDestination(icon: Icon(Icons.list_alt), label: 'Log'),
            NavigationDestination(icon: Icon(Icons.newspaper), label: 'Berita'),
          ],
        ),
      ),
    );
  }

  // ---------- Header ----------
  Widget _header() {
    return Container(
      width: double.infinity,
      color: _navy,
      padding: EdgeInsets.fromLTRB(
        20,
        MediaQuery.paddingOf(context).top + 14,
        20,
        16,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'DASHBOARD',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 10,
                  letterSpacing: 2,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Pakar Cabai',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          PopupMenuButton<String>(
            tooltip: 'Akun',
            onSelected: (action) {
              if (action == 'create_admin') {
                _createAdminAccount();
              } else {
                _logout();
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'create_admin',
                child: Text('Buat akun admin'),
              ),
              PopupMenuItem(value: 'logout', child: Text('Keluar')),
            ],
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: _red, width: 2),
              ),
              child: CircleAvatar(
                radius: 20,
                backgroundColor: Colors.green.shade700,
                backgroundImage: const AssetImage(_image),
                onBackgroundImageError: (error, stack) {},
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// Isi tab Beranda
// =============================================================================

class _HomeTab extends StatelessWidget {
  const _HomeTab({
    required this.petaniCount,
    required this.deteksiCount,
    required this.latestLog,
    required this.isLoading,
    required this.onRefresh,
  });

  final int petaniCount;
  final int deteksiCount;
  final DetectionLog? latestLog;
  final bool isLoading;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const _HeroCard(),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  value: isLoading
                      ? '--'
                      : petaniCount.toString().padLeft(2, '0'),
                  label: 'Petani',
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: _StatCard(
                  value: isLoading
                      ? '--'
                      : deteksiCount.toString().padLeft(2, '0'),
                  label: 'Deteksi',
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          const _SectionTitle('Hot News'),
          const _HotNewsCard(),
          const SizedBox(height: 22),
          const _SectionTitle('Aktivitas terbaru', action: 'Lihat'),
          if (latestLog != null)
            _RecentActivityCard(log: latestLog!)
          else
            const _EmptyRecentActivityCard(),
          const SizedBox(height: 22),
          const Text(
            'MULAI DI SINI',
            style: TextStyle(fontSize: 9, letterSpacing: 1.5, color: _grey),
          ),
          const SizedBox(height: 4),
          const Text(
            'Panduan Cabai',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: _navy,
            ),
          ),
          const SizedBox(height: 12),
          const Row(
            children: [
              Expanded(child: AdminInfoWawasanCard()),
              SizedBox(width: 10),
              Expanded(child: AdminKiatPertanianCard()),
              SizedBox(width: 10),
              Expanded(child: AdminSolusiMasalahCard()),
            ],
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _EmptyRecentActivityCard extends StatelessWidget {
  const _EmptyRecentActivityCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE3E5F0)),
      ),
      child: const Text(
        'Belum ada aktivitas diagnosa.',
        style: TextStyle(fontSize: 11, color: _grey),
      ),
    );
  }
}

class _RecentActivityCard extends StatelessWidget {
  const _RecentActivityCard({required this.log});

  final DetectionLog log;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE3E5F0)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CircleAvatar(
            radius: 18,
            backgroundColor: Color(0xFFEDEFFA),
            child: Icon(Icons.person_outline, size: 20, color: _navy),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  log.name,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _navy,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  log.disease,
                  style: const TextStyle(fontSize: 11, color: _grey),
                ),
                const SizedBox(height: 6),
                Text(
                  log.note,
                  style: const TextStyle(
                    fontSize: 10,
                    color: _grey,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFFE3F6EE),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '${log.confidence}%',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1E9E6A),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------- Kartu hero (gambar + teks) ----------
class _HeroCard extends StatelessWidget {
  const _HeroCard();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: SizedBox(
        height: 150,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              _image,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stack) =>
                  Container(color: Colors.green.shade800),
            ),
            // Lapisan gelap supaya teks putih terbaca
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [Color(0xE61B2250), Color(0x801B2250)],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _red,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'SISTEM AKTIF',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Pantau kesehatan\ncabai lebih cepat.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      height: 1.25,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------- Kartu statistik ----------
class _StatCard extends StatelessWidget {
  const _StatCard({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE3E5F0)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: _navy,
            ),
          ),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 10, color: _grey)),
        ],
      ),
    );
  }
}

// ---------- Judul section ----------
class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title, {this.action});

  final String title;
  final String? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: _navy,
            ),
          ),
          if (action != null)
            Text(action!, style: const TextStyle(fontSize: 11, color: _red)),
        ],
      ),
    );
  }
}

// ---------- Hot News ----------
class _HotNewsCard extends StatelessWidget {
  const _HotNewsCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFDEBEB),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF8D3D3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: _red,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'TERBARU',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'Peringatan',
                style: TextStyle(fontSize: 10, color: _grey),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'Waspadai Antraknosa Saat Musim Hujan',
            style: TextStyle(
              color: _red,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Kelembapan tinggi mempercepat penyebaran antraknosa. '
            'Periksa buah cabai secara rutin dan segera pisahkan '
            'buah yang terinfeksi.',
            style: TextStyle(color: _red, fontSize: 11, height: 1.4),
          ),
        ],
      ),
    );
  }
}
