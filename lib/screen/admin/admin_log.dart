import 'dart:ui' show PointerDeviceKind;
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:diagnosa_cabai_1/constants/api_config.dart';

const _navy = Color(0xFF1B2250);
const _grey = Color(0xFF8A8F9C);
const _border = Color(0xFFE3E5F0);

// =============================================================================
// Model
// =============================================================================

class Farmer {
  const Farmer({required this.name, required this.location});

  final String name;
  final String location;
}

class DetectionLog {
  const DetectionLog({
    required this.name,
    required this.disease,
    required this.confidence,
    required this.note,
  });

  final String name;
  final String disease;
  final int confidence;
  final String note;
}

const adminDetectionLogs = [
  DetectionLog(
    name: 'Agus Pranoto',
    disease: 'Antraknosa',
    confidence: 92,
    note:
        'Bercak cekung ditemukan pada beberapa buah setelah hujan '
        'tiga hari berturut-turut.',
  ),
  DetectionLog(
    name: 'Siti Rahma',
    disease: 'Keriting Daun',
    confidence: 66,
    note:
        'Daun muda mulai menggulung dan pertumbuhan tanaman tampak '
        'melambat.',
  ),
  DetectionLog(
    name: 'Budi Santoso',
    disease: 'Layu Fusarium',
    confidence: 78,
    note:
        'Tanaman layu pada siang hari dan kembali segar sebagian pada '
        'sore hari.',
  ),
];

// =============================================================================
// Halaman Log (isi tab, tanpa header karena header ada di dashboard)
// =============================================================================

class AdminLogPage extends StatefulWidget {
  const AdminLogPage({super.key});

  @override
  State<AdminLogPage> createState() => _AdminLogPageState();
}

class _AdminLogPageState extends State<AdminLogPage> {
  List<Farmer> _farmers = [];
  List<DetectionLog> _logs = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final response = await http
          .get(apiUri('admin_data.php'))
          .timeout(const Duration(seconds: 20));
      final decoded = jsonDecode(response.body);
      if (response.statusCode != 200 ||
          decoded is! Map<String, dynamic> ||
          decoded['status'] != 'success') {
        throw Exception(
          decoded is Map ? decoded['message'] : 'Gagal memuat log.',
        );
      }

      final farmers = <Farmer>[];
      if (decoded['farmers'] is List) {
        for (final item in decoded['farmers'] as List) {
          if (item is Map) {
            farmers.add(
              Farmer(
                name: item['name']?.toString() ?? '-',
                location: item['location']?.toString() ?? '-',
              ),
            );
          }
        }
      }

      final logs = <DetectionLog>[];
      if (decoded['logs'] is List) {
        for (final item in decoded['logs'] as List) {
          if (item is Map) {
            logs.add(
              DetectionLog(
                name: item['name']?.toString() ?? '-',
                disease: item['disease']?.toString() ?? '-',
                confidence: (item['confidence'] as num?)?.toInt() ?? 0,
                note: item['note']?.toString() ?? '-',
              ),
            );
          }
        }
      }

      if (!mounted) return;
      setState(() {
        _farmers = farmers;
        _logs = logs;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const _SectionTitle('Petani Baru'),
          SizedBox(
            height: 104,
            // Agar daftar bisa digeser dengan mouse saat dibuka di Chrome.
            child: ScrollConfiguration(
              behavior: ScrollConfiguration.of(context).copyWith(
                dragDevices: {PointerDeviceKind.touch, PointerDeviceKind.mouse},
              ),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _farmers.length,
                separatorBuilder: (context, index) => const SizedBox(width: 10),
                itemBuilder: (context, index) =>
                    _FarmerCard(farmer: _farmers[index]),
              ),
            ),
          ),
          const SizedBox(height: 22),
          const _SectionTitle('Catatan Deteksi'),
          if (_logs.isEmpty)
            const Text(
              'Belum ada catatan deteksi.',
              style: TextStyle(fontSize: 11, color: _grey),
            )
          else
            for (final log in _logs) _DetectionCard(log: log),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: _navy,
        ),
      ),
    );
  }
}

// ---------- Kartu petani ----------
class _FarmerCard extends StatelessWidget {
  const _FarmerCard({required this.farmer});

  final Farmer farmer;

  @override
  Widget build(BuildContext context) {
    final initial = farmer.name.isEmpty ? '?' : farmer.name[0].toUpperCase();

    return Container(
      width: 150,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: const Color(0xFFEDEFFA),
            child: Text(
              initial,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: _navy,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            farmer.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: _navy,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            farmer.location,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 10, color: _grey),
          ),
        ],
      ),
    );
  }
}

// ---------- Kartu catatan deteksi ----------
class _DetectionCard extends StatelessWidget {
  const _DetectionCard({required this.log});

  final DetectionLog log;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      log.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _navy,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      log.disease,
                      style: const TextStyle(fontSize: 10, color: _grey),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE3F6EE),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${log.confidence}%',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1E9E6A),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            log.note,
            style: const TextStyle(fontSize: 10, color: _grey, height: 1.4),
          ),
        ],
      ),
    );
  }
}
