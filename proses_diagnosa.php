<?php
// Izinkan semua domain dan metode
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, GET, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Authorization");

// Tangkap request "OPTIONS" dari Chrome dan langsung beri lampu hijau
if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') {
    http_response_code(200);
    exit();
}

include 'koneksi.php';

// 1. Menerima data JSON dari Flutter (Kumpulan ID Gejala yang dijawab "YA")
$inputJSON = file_get_contents('php://input');
$input = json_decode($inputJSON, TRUE);

if (!isset($input['gejala']) || empty($input['gejala'])) {
    echo json_encode([
        "status" => "success",
        "nama_penyakit" => "Tanaman Sehat / Gejala Tidak Dikenali",
        "cf" => 0,
        "solusi" => "Pertahankan pola perawatan, pemupukan berkala, dan penyiraman yang teratur."
    ]);
    exit;
}

$gejala_user = $input['gejala'];

// 2. FORWARD CHAINING: Mencari penyakit berdasarkan gejala yang dipilih
$skor_penyakit = [];

foreach ($gejala_user as $kode_gejala) {
    // Cari gejala ini merujuk ke penyakit apa saja di aturan pakar
    $kode_gejala = mysqli_real_escape_string($conn, $kode_gejala);
    $query = "SELECT kode_penyakit FROM aturan_pakar WHERE kode_gejala = '$kode_gejala'";
    $result = mysqli_query($conn, $query);

    while ($row = mysqli_fetch_assoc($result)) {
        $kp = $row['kode_penyakit'];
        if (!isset($skor_penyakit[$kp])) {
            $skor_penyakit[$kp] = [];
        }
        // Simpan gejala yang cocok untuk penyakit tersebut
        array_push($skor_penyakit[$kp], $kode_gejala);
    }
}

// Jika tidak ada penyakit yang cocok sama sekali
if (empty($skor_penyakit)) {
    echo json_encode([
        "status" => "success",
        "nama_penyakit" => "Penyakit Tidak Ditemukan",
        "cf" => 0,
        "solusi" => "Silakan konsultasikan lebih lanjut dengan pakar pertanian terdekat."
    ]);
    exit;
}

// 3. CERTAINTY FACTOR: Menghitung persentase kepastian tertinggi
$penyakit_tertinggi = "";
$cf_tertinggi = 0;

foreach ($skor_penyakit as $kode_penyakit => $gejala_cocok) {
    $cf_gabungan = 0;

    foreach ($gejala_cocok as $g) {
        // Simulasi Nilai Pakar (Untuk MVP, kita asumsikan bobot pakar per gejala adalah 0.8)
        // Rumus CF = CF Pakar * CF User (User menjawab YA = 1.0)
        $cf_gejala = 0.8 * 1.0;

        // Rumus CF Combine
        if ($cf_gabungan == 0) {
            $cf_gabungan = $cf_gejala;
        } else {
            $cf_gabungan = $cf_gabungan + ($cf_gejala * (1 - $cf_gabungan));
        }
    }

    // Bandingkan untuk mencari penyakit dengan nilai CF terbesar
    if ($cf_gabungan > $cf_tertinggi) {
        $cf_tertinggi = $cf_gabungan;
        $penyakit_tertinggi = $kode_penyakit;
    }
}

// 4. Ambil Detail Penyakit Tertinggi dari Database
$query_detail = "SELECT nama_penyakit, solusi FROM penyakit WHERE kode_penyakit = '$penyakit_tertinggi'";
$result_detail = mysqli_query($conn, $query_detail);
$data_penyakit = mysqli_fetch_assoc($result_detail);

// 5. Kembalikan Hasil ke Flutter
echo json_encode([
    "status" => "success",
    "nama_penyakit" => $data_penyakit['nama_penyakit'],
    "cf" => $cf_tertinggi,
    "solusi" => $data_penyakit['solusi']
]);

mysqli_close($conn);
?>