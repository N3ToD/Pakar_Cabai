import "package:diagnosa_cabai_1/screen/diagnosa_page.dart";
import "package:diagnosa_cabai_1/auth/login.dart";
import "package:flutter/material.dart";
import "package:diagnosa_cabai_1/screen/user_profile.dart";
import "package:diagnosa_cabai_1/screen/history_diagnosa.dart";

// 1. Ubah menjadi StatefulWidget
class HomePage extends StatefulWidget {
  final bool isLoggedIn;
  const HomePage({super.key, this.isLoggedIn = false});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // 2. Deklarasikan variabel _selectedIndex (dimulai dari tab 0 alias Home)
  int _selectedIndex = 0;
  late bool _isLoggedIn;

  @override
  void initState() {
    super.initState();
    _isLoggedIn = widget.isLoggedIn;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      //appBarStart
      appBar: appBar(),
      //appbarEnd

      //bodyStart
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. BAGIAN GAMBAR HEADER DENGAN TEKS (Hero Section)
            Stack(
              children: [
                const Background(),
                const Positioned(
                  left: 20,
                  bottom: 20,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Selamat Datang,\nPetani Cabai!",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          height: 1.2, // Jarak antar baris teks
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        "Jaga kesehatan tanaman Anda.",
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // 2. BAGIAN "Layanan Pakar" (Menu Bawah)
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Layanan Pakar",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 15),

                  // Row berisi 2 Kotak (Card) berdampingan
                  Row(
                    children: [
                      // Kotak Kiri (Mulai Diagnosa)
                      Expanded(
                        child: _buildMenuCard(
                          icon: Icons.search_rounded,
                          title: "Mulai Diagnosa Gejala",
                          subtitle:
                              "Identifikasi penyakit dengan metode Forward Chaining & CF.",
                          buttonText: "Diagnosa Sekarang",
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const DiagnosaScreen(),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 15), // Spasi tengah
                      // Kotak Kanan (Daftar Penyakit)
                      Expanded(
                        child: _buildMenuCard(
                          icon: Icons.menu_book_rounded,
                          title: "Daftar Penyakit & Solusi",
                          subtitle:
                              "Cari tahu jenis penyakit dan cara penanganannya.",
                          buttonText: "Buka Katalog",
                          onTap: () {},
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // -- Tips & Informasi --
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Tips Harian: Siram tanaman cabaimu pada pagi atau sore hari untuk menjaga kelembaban tanah tanpa memicu jamur.",
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            // -- Headline News --
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Headline News"),
                  const SizedBox(height: 12),
                  Image.network('https://picsum.photos/250?image=9'),
                  // Kartu/list berita di sini
                ],
              ),
            ),
          ],
        ),
      ),
      //bodyEnd

      //BottomNavigationBarStart
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        selectedItemColor: const Color.fromARGB(
          255,
          34,
          114,
          43,
        ), // Hijau saat aktif
        unselectedItemColor: const Color(
          0xff757575,
        ), // Abu-abu saat tidak aktif
        type: BottomNavigationBarType.shifting,
        onTap: (index) {
          if (index == 1) {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const HistoryDiagnosaScreen(),
              ),
            );
            return;
          }

          if (index == 2) {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (context) => const UserProfilePage()),
            );
            return;
          }

          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined), // Ikon garis luar (tidak aktif)
            activeIcon: Icon(
              Icons.home,
            ), // Ikon padat penuh (saat diklik/aktif)
            label: "Beranda",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history_outlined),
            activeIcon: Icon(Icons.history),
            label: "Riwayat",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: "Profile",
          ),
        ],
      ),
      //BottomNavigationBarEnd
    );
  }

  AppBar appBar() {
    return AppBar(
      automaticallyImplyLeading: false,
      leading: SizedBox.shrink(),
      backgroundColor: const Color.fromARGB(255, 34, 114, 43),
      elevation: 0,
      title: const Padding(
        padding: EdgeInsets.only(left: 0),
        child: Text(
          "Pakar Cabai",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        // textAlign: TextAlign.left,
      ),
      // centerTitle: false,
      actions: [
        IconButton(
          icon: Icon(Icons.notifications, color: Colors.white),
          onPressed: () {},
          style: ButtonStyle(shape: WidgetStatePropertyAll(CircleBorder())),
        ),
        // Ikon Login / Logout yang berubah berdasarkan state
        IconButton(
          icon: Icon(
            _isLoggedIn ? Icons.logout : Icons.login,
            color: Colors.white,
          ),
          tooltip: _isLoggedIn ? "Logout" : "Login",
          onPressed: () {
            if (_isLoggedIn) {
              // Tampilkan dialog konfirmasi logout
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text("Konfirmasi Logout"),
                  content: const Text("Apakah Anda yakin ingin keluar?"),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text("Batal"),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context); // Tutup dialog
                        setState(() {
                          _isLoggedIn = false;
                        });
                        // Kembali ke halaman login
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                const LoginScreen(isRegister: false),
                          ),
                        );
                      },
                      child: const Text(
                        "Logout",
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              );
            } else {
              // Navigasi ke halaman login
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const LoginScreen(isRegister: false),
                ),
              );
            }
          },
          style: ButtonStyle(shape: WidgetStatePropertyAll(CircleBorder())),
        ),
      ],
    );
  }

  // --- WIDGET BANTUAN UNTUK MEMBUAT KOTAK MENU ---
  Widget _buildMenuCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required String buttonText,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: const Color.fromARGB(255, 34, 114, 43),
                size: 30,
              ),
            ),
            const SizedBox(height: 15),
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 11, color: Colors.grey),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 15),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onTap,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 34, 114, 43),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child: Text(buttonText, style: const TextStyle(fontSize: 11)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class Background extends StatelessWidget {
  const Background({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SizedBox(
          width: double.infinity,
          height: 250,
          child: Image.asset("assets/img/cabai_bg.jpeg", fit: BoxFit.cover),
        ),
        Container(
          width: double.infinity,
          height: 250,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.transparent, Colors.black87],
            ),
          ),
        ),
      ],
    );
  }
}
