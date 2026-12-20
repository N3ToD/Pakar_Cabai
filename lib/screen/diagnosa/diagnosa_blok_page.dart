import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:diagnosa_cabai_1/constants/api_config.dart';
import 'diagnosa_pohon_page.dart';

/// Layar pertama alur diagnosa: user memasukkan kode blok dan jumlah
/// pohon (5-10), lalu backend membuat sesi diagnosa_blok + diagnosa_pohon.
class DiagnosaBlokScreen extends StatefulWidget {
  final int userId;

  const DiagnosaBlokScreen({super.key, required this.userId});

  @override
  State<DiagnosaBlokScreen> createState() => _DiagnosaBlokScreenState();
}

class _DiagnosaBlokScreenState extends State<DiagnosaBlokScreen> {
  final _kodeBlokController = TextEditingController();
  int _jumlahPohon = 5;
  bool _isSubmitting = false;

  Future<void> _mulaiPemeriksaan() async {
    final kodeBlok = _kodeBlokController.text.trim();
    if (kodeBlok.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Kode blok wajib diisi.')));
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final response = await http
          .post(
            apiUri('mulai_blok.php'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'user_id': widget.userId,
              'kode_blok': kodeBlok,
              'jumlah_pohon': _jumlahPohon,
            }),
          )
          .timeout(const Duration(seconds: 20));

      final decoded = jsonDecode(response.body);
      if (response.statusCode != 200 || decoded['status'] != 'success') {
        throw Exception(
          decoded['message'] ?? 'Gagal memulai pemeriksaan blok.',
        );
      }

      final daftarPohon = (decoded['pohon'] as List)
          .map<PohonInfo>(
            (p) => (
              diagnosaPohonId: p['diagnosa_pohon_id'] as int,
              nomorPohon: p['nomor_pohon'] as int,
            ),
          )
          .toList();

      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => DiagnosaPohonScreen(
            diagnosaBlokId: decoded['diagnosa_blok_id'] as int,
            kodeBlok: kodeBlok,
            daftarPohon: daftarPohon,
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$error')));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  void dispose() {
    _kodeBlokController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text(
          'Diagnosa Per Blok',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF2E7D32),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Kode Blok',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _kodeBlokController,
              textCapitalization: TextCapitalization.characters,
              decoration: InputDecoration(
                hintText: 'Contoh: A-01',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Jumlah Pohon: $_jumlahPohon',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            Slider(
              value: _jumlahPohon.toDouble(),
              min: 5,
              max: 10,
              divisions: 5,
              label: '$_jumlahPohon',
              activeColor: const Color(0xFF2E7D32),
              onChanged: (value) =>
                  setState(() => _jumlahPohon = value.round()),
            ),
            const Text(
              'Satu blok berisi 5-10 pohon. Setiap pohon akan diperiksa satu per satu.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _isSubmitting ? null : _mulaiPemeriksaan,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2E7D32),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isSubmitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text(
                      'Mulai Pemeriksaan',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
