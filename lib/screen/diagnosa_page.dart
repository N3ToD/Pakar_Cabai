import 'package:flutter/material.dart';
import 'package:diagnosa_cabai_1/screen/hasilpage.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class DiagnosaScreen extends StatefulWidget {
  const DiagnosaScreen({super.key});

  @override
  State<DiagnosaScreen> createState() => _DiagnosaScreenState();
}

class _DiagnosaScreenState extends State<DiagnosaScreen> {
  // 1. Data Dummy Gejala (Nanti kita ganti pakai data dari MySQL/PHP)
  final List<Map<String, String>> _listGejala = [
    {
      "id": "G001",
      "pertanyaan":
          "Apakah terdapat bercak hitam kecokelatan pada permukaan buah?",
    },
    {"id": "G002", "pertanyaan": "Apakah seluruh permukaan buah berkerut?"},
    {
      "id": "G005",
      "pertanyaan":
          "Apakah daun berbentuk bulat kecil dan terdapat bercak kering?",
    },
    {"id": "G007", "pertanyaan": "Apakah daun menguning dan rontok?"},
  ];

  // 2. Variabel Pelacak Status (State)
  int _currentIndex = 0; // Melacak kuesioner ke-berapa
  final List<String> _gejalaTerpilih =
      []; // Menyimpan ID gejala jika user menjawab "YA"
  bool _isFinished = false;

  // 3. Logika Saat Tombol Ditekan
  void _jawabPertanyaan(bool isYa) {
    if (_isFinished) return;

    setState(() {
      // Jika petani menjawab YA, simpan ID gejalanya
      if (isYa) {
        _gejalaTerpilih.add(_listGejala[_currentIndex]["id"]!);
      }

      // Pindah ke pertanyaan selanjutnya
      if (_currentIndex < _listGejala.length - 1) {
        _currentIndex++;
      } else {
        // Jika sudah di pertanyaan terakhir, saatnya eksekusi hasil!
        _isFinished = true;
        _selesaiDiagnosa();
      }
    });
  }

  // void _selesaiDiagnosa() {
  //   // Sementara kita buat logika penentu dummy berdasarkan apakah ada gejala yang dipilih
  //   String penyakitTerdeteksi = "Penyakit Busuk Buah Antarknosa";
  //   double cfHasil = 0.85; // Contoh nilai CF 85%
  //   String solusiPenyakit =
  //       "1. Musnahkan buah cabai yang terinfeksi agar tidak menular.\n2. Lakukan penyemprotan fungisida secara berkala.\n3. Atur jarak tanam agar kelembaban terjaga.";

  //   if (_gejalaTerpilih.isEmpty) {
  //     penyakitTerdeteksi = "Tanaman Sehat / Gejala Tidak Cocok";
  //     cfHasil = 0.0;
  //     solusiPenyakit =
  //         "Pertahankan pola perawatan, pemupukan berkala, dan penyiraman yang teratur.";
  //   }

  //   // Pindah ke halaman hasil sambil melempar data
  //   Navigator.pushReplacement(
  //     context,
  //     MaterialPageRoute(
  //       builder: (context) => HasilScreen(
  //         namaPenyakit: penyakitTerdeteksi,
  //         nilaiCF: cfHasil,
  //         solusi: solusiPenyakit,
  //       ),
  //     ),
  //   );
  // }

  Future<void> _selesaiDiagnosa() async {
    // Memunculkan loading indikator saat aplikasi sedang menghitung
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      // PERHATIAN: Jika pakai Emulator Android, gunakan IP 10.0.2.2 untuk memanggil localhost XAMPP
      // Ganti 'api_pakar_cabai' dengan nama folder htodcs kamu
      final url = Uri.parse(
        "http://localhost/diagnosa_cabai_1/proses_diagnosa.php",
      );

      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"gejala": _gejalaTerpilih}),
      );

      // Tutup loading indikator
      Navigator.pop(context);

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);

        // Lempar data asli dari PHP ke Halaman Hasil
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => HasilScreen(
              namaPenyakit: result['nama_penyakit'],
              nilaiCF: double.parse(result['cf'].toString()),
              solusi: result['solusi'],
            ),
          ),
        );
      } else {
        throw Exception("Gagal terhubung ke server");
      }
    } catch (e) {
      Navigator.pop(context); // Tutup loading jika error
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Terjadi kesalahan: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text(
          "Kuesioner Diagnosa",
          style: TextStyle(color: Colors.black),
        ),
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.black),
        elevation: 1,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Indikator Progres
            Text(
              "Pertanyaan ${_currentIndex + 1} dari ${_listGejala.length}",
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.grey,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 30),

            // Kotak Pertanyaan Utama
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withValues(alpha: 0.1),
                    blurRadius: 10,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Text(
                _listGejala[_currentIndex]["pertanyaan"]!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  height: 1.4,
                ),
              ),
            ),

            const SizedBox(height: 50),

            // Tombol YA dan TIDAK
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _jawabPertanyaan(false),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red[400],
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: const Text(
                      "TIDAK",
                      style: TextStyle(fontSize: 18, color: Colors.white),
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _jawabPertanyaan(true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2E7D32),
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: const Text(
                      "YA",
                      style: TextStyle(fontSize: 18, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
