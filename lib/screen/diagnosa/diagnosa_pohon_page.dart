import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:diagnosa_cabai_1/constants/api_config.dart';

import 'hasil_blok_page.dart';

typedef PohonInfo = ({int diagnosaPohonId, int nomorPohon});

class _Gejala {
  final String kode;
  final String nama;

  const _Gejala({required this.kode, required this.nama});
}

class DiagnosaPohonScreen extends StatefulWidget {
  final int diagnosaBlokId;
  final String kodeBlok;
  final List<PohonInfo> daftarPohon;

  const DiagnosaPohonScreen({
    super.key,
    required this.diagnosaBlokId,
    required this.kodeBlok,
    required this.daftarPohon,
  });

  @override
  State<DiagnosaPohonScreen> createState() => _DiagnosaPohonScreenState();
}

class _DiagnosaPohonScreenState extends State<DiagnosaPohonScreen> {
  List<_Gejala> _gejala = [];
  final Set<String> _gejalaDipilih = {};
  bool _isLoading = true;
  bool _isSubmitting = false;
  String? _errorMessage;
  int _pohonIndex = 0;

  @override
  void initState() {
    super.initState();
    _muatGejala();
  }

  Future<void> _muatGejala() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await http
          .get(apiUri('daftar_gejala.php'))
          .timeout(const Duration(seconds: 20));
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic> ||
          response.statusCode != 200 ||
          decoded['status'] != 'success' ||
          decoded['gejala'] is! List) {
        throw const FormatException('Data gejala tidak valid.');
      }

      final gejala = (decoded['gejala'] as List).map((item) {
        if (item is! Map<String, dynamic> ||
            item['kode_gejala'] is! String ||
            item['nama_gejala'] is! String) {
          throw const FormatException('Data gejala tidak lengkap.');
        }
        return _Gejala(
          kode: item['kode_gejala'] as String,
          nama: item['nama_gejala'] as String,
        );
      }).toList();

      if (!mounted) return;
      setState(() {
        _gejala = gejala;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = error.toString();
        _isLoading = false;
      });
    }
  }

  Future<Map<String, dynamic>> _postJson(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    final response = await http
        .post(
          apiUri(endpoint),
          headers: const {'Content-Type': 'application/json'},
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 20));
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Format respons server tidak valid.');
    }
    if (response.statusCode != 200 || decoded['status'] != 'success') {
      final message = decoded['message'];
      throw Exception(
        message is String ? message : 'Permintaan diagnosa gagal.',
      );
    }
    return decoded;
  }

  Future<void> _lanjutkanDiagnosa() async {
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);

    try {
      final pohon = widget.daftarPohon[_pohonIndex];
      await _postJson('diagnosa_pohon.php', {
        'diagnosa_pohon_id': pohon.diagnosaPohonId,
        'gejala': _gejalaDipilih.toList(),
      });

      if (_pohonIndex < widget.daftarPohon.length - 1) {
        if (!mounted) return;
        setState(() {
          _pohonIndex++;
          _gejalaDipilih.clear();
          _isSubmitting = false;
        });
        return;
      }

      final hasil = await _postJson('selesai_blok.php', {
        'diagnosa_blok_id': widget.diagnosaBlokId,
      });
      if (!mounted) return;
      await Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => HasilBlokScreen(data: hasil)),
      );
    } catch (error) {
      if (!mounted) return;
      final message = error.toString().replaceFirst('Exception: ', '');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pohon = widget.daftarPohon[_pohonIndex];

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: Text('Diagnosa Blok ${widget.kodeBlok}'),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Gagal memuat gejala: $_errorMessage',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _muatGejala,
                      child: const Text('Coba lagi'),
                    ),
                  ],
                ),
              ),
            )
          : Column(
              children: [
                LinearProgressIndicator(
                  value: (_pohonIndex + 1) / widget.daftarPohon.length,
                  color: const Color(0xFF2E7D32),
                  backgroundColor: Colors.green.shade100,
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    'Pohon ${pohon.nomorPohon} dari ${widget.daftarPohon.length}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Expanded(
                  child: _gejala.isEmpty
                      ? const Center(child: Text('Belum ada data gejala.'))
                      : ListView(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          children: _gejala
                              .map(
                                (item) => Card(
                                  child: CheckboxListTile(
                                    value: _gejalaDipilih.contains(item.kode),
                                    title: Text(item.nama),
                                    subtitle: const Text(
                                      'Centang jika terlihat',
                                    ),
                                    activeColor: const Color(0xFF2E7D32),
                                    onChanged: _isSubmitting
                                        ? null
                                        : (selected) {
                                            setState(() {
                                              if (selected == true) {
                                                _gejalaDipilih.add(item.kode);
                                              } else {
                                                _gejalaDipilih.remove(
                                                  item.kode,
                                                );
                                              }
                                            });
                                          },
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isSubmitting ? null : _lanjutkanDiagnosa,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2E7D32),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: _isSubmitting
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              _pohonIndex < widget.daftarPohon.length - 1
                                  ? 'Lanjut ke pohon berikutnya'
                                  : 'Selesaikan diagnosa blok',
                            ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
