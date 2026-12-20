import 'package:flutter/material.dart';

/// Menampilkan hasil analisis KESELURUHAN BLOK (dibuat setelah semua
/// pohon diperiksa), lengkap dengan rincian diagnosa tiap pohon.
/// [data] adalah JSON hasil dari selesai_blok.php.
class HasilBlokScreen extends StatelessWidget {
  final Map<String, dynamic> data;

  const HasilBlokScreen({super.key, required this.data});

  Color _warnaTingkat(String tingkat) {
    switch (tingkat) {
      case 'sehat':
        return const Color(0xFF2E7D32);
      case 'ringan':
        return Colors.amber[700]!;
      case 'sedang':
        return Colors.orange[800]!;
      case 'berat':
        return Colors.red[700]!;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final String kodeBlok = data['kode_blok'] ?? '-';
    final int jumlahPohon = data['jumlah_pohon'] ?? 0;
    final int jumlahTerinfeksi = data['jumlah_terinfeksi'] ?? 0;
    final num persenTerinfeksi = data['persen_terinfeksi'] ?? 0;
    final String tingkat = data['tingkat'] ?? 'sehat';
    final String namaPenyakit = data['nama_penyakit'] ?? 'Blok Sehat';
    final String solusi = data['solusi'] ?? '-';
    final List detailPohon = data['detail_pohon'] ?? [];
    final warnaTingkat = _warnaTingkat(tingkat);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('Hasil Analisis Blok', style: TextStyle(color: Colors.white, fontSize: 18)),
        backgroundColor: const Color(0xFF2E7D32),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- RINGKASAN BLOK ---
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(color: Colors.grey.withValues(alpha: 0.1), blurRadius: 10, spreadRadius: 2),
                ],
              ),
              child: Column(
                children: [
                  Text('Blok $kodeBlok ($jumlahPohon pohon)',
                      style: const TextStyle(fontSize: 14, color: Colors.black54)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                      color: warnaTingkat.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Tingkat: ${tingkat.toUpperCase()}',
                      style: TextStyle(color: warnaTingkat, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5E9),
                      shape: BoxShape.circle,
                      border: Border.all(color: warnaTingkat, width: 3),
                    ),
                    child: Center(
                      child: Text(
                        '${persenTerinfeksi.toStringAsFixed(0)}%',
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: warnaTingkat),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '$jumlahTerinfeksi dari $jumlahPohon pohon terindikasi $namaPenyakit',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),
            const Text('Solusi Tindakan:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.green.withValues(alpha: 0.2)),
              ),
              child: Text(solusi, style: const TextStyle(fontSize: 15, height: 1.6)),
            ),

            const SizedBox(height: 24),
            const Text('Detail Per Pohon:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ...detailPohon.map((p) {
              final bool sehat = p['sehat'] ?? true;
              final num cf = p['cf'] ?? 0;
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: sehat ? Colors.green[100] : Colors.red[100],
                      child: Text(
                        '${p['nomor_pohon']}',
                        style: TextStyle(color: sehat ? Colors.green[800] : Colors.red[800], fontSize: 12),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        sehat ? 'Sehat' : '${p['nama_penyakit']} (${(cf * 100).toStringAsFixed(0)}%)',
                      ),
                    ),
                  ],
                ),
              );
            }),

            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2E7D32),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Selesai & Kembali', style: TextStyle(fontSize: 16, color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}