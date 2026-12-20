<?php
// diagnosa_pohon.php
// Menerima jawaban gejala (Ya/Tidak) untuk SATU pohon, menjalankan
// forward chaining + Certainty Factor, lalu menyimpan hasilnya.
// Dipanggil sekali untuk setiap pohon dalam satu blok.

header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, GET, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Authorization");

if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') {
    http_response_code(200);
    exit();
}

include 'koneksi.php';
header('Content-Type: application/json');

$input = json_decode(file_get_contents('php://input'), true);

$diagnosa_pohon_id = isset($input['diagnosa_pohon_id']) ? (int) $input['diagnosa_pohon_id'] : 0;
$gejala_user       = (isset($input['gejala']) && is_array($input['gejala'])) ? $input['gejala'] : [];

if ($diagnosa_pohon_id <= 0) {
    http_response_code(400);
    echo json_encode(["status" => "error", "message" => "diagnosa_pohon_id wajib diisi."]);
    exit;
}

// 1. Simpan jawaban gejala pohon ini (hanya yang dijawab "Ya", cf_user = 1.0)
$stmtGejala = mysqli_prepare(
    $conn,
    "INSERT INTO diagnosa_pohon_gejala (diagnosa_pohon_id, kode_gejala, cf_user)
     VALUES (?, ?, 1.00)
     ON DUPLICATE KEY UPDATE cf_user = VALUES(cf_user)"
);
foreach ($gejala_user as $kode_gejala) {
    mysqli_stmt_bind_param($stmtGejala, "is", $diagnosa_pohon_id, $kode_gejala);
    mysqli_stmt_execute($stmtGejala);
}
mysqli_stmt_close($stmtGejala);

// 2. Forward chaining: cari semua penyakit yang terkait gejala yang dijawab "Ya"
$skor_penyakit = []; // kode_penyakit => [cf_pakar, cf_pakar, ...]

if (!empty($gejala_user)) {
    $placeholders = implode(',', array_fill(0, count($gejala_user), '?'));
    $types = str_repeat('s', count($gejala_user));
    $query = "SELECT kode_penyakit, cf_pakar FROM aturan_pakar WHERE kode_gejala IN ($placeholders)";
    $stmt = mysqli_prepare($conn, $query);
    mysqli_stmt_bind_param($stmt, $types, ...$gejala_user);
    mysqli_stmt_execute($stmt);
    $result = mysqli_stmt_get_result($stmt);
    while ($row = mysqli_fetch_assoc($result)) {
        $skor_penyakit[$row['kode_penyakit']][] = (float) $row['cf_pakar'];
    }
    mysqli_stmt_close($stmt);
}

// 3. Certainty Factor combine per penyakit (CF = CF_pakar * CF_user, lalu digabung)
$hasil_pohon = []; // kode_penyakit => cf_gabungan
foreach ($skor_penyakit as $kode_penyakit => $daftar_cf_pakar) {
    $cf_gabungan = 0.0;
    foreach ($daftar_cf_pakar as $cf_pakar) {
        $cf_gejala = $cf_pakar * 1.0; // cf_user untuk jawaban "Ya" = 1.0
        $cf_gabungan = ($cf_gabungan == 0.0)
            ? $cf_gejala
            : $cf_gabungan + ($cf_gejala * (1 - $cf_gabungan));
    }
    $hasil_pohon[$kode_penyakit] = round($cf_gabungan, 4);
}

// 4. Simpan satu baris hasil_diagnosa_pohon untuk SETIAP penyakit yang cocok
$stmtHasil = mysqli_prepare(
    $conn,
    "INSERT INTO hasil_diagnosa_pohon (diagnosa_pohon_id, kode_penyakit, cf_hasil)
     VALUES (?, ?, ?)
     ON DUPLICATE KEY UPDATE cf_hasil = VALUES(cf_hasil)"
);
$penyakit_terbaik = null;
$cf_terbaik = 0.0;
foreach ($hasil_pohon as $kode_penyakit => $cf) {
    mysqli_stmt_bind_param($stmtHasil, "isd", $diagnosa_pohon_id, $kode_penyakit, $cf);
    mysqli_stmt_execute($stmtHasil);
    if ($cf > $cf_terbaik) {
        $cf_terbaik = $cf;
        $penyakit_terbaik = $kode_penyakit;
    }
}
mysqli_stmt_close($stmtHasil);

// 5. Balas ke Flutter. Ini hasil SEMENTARA pohon ini saja —
//    aplikasi akan lanjut ke pohon berikutnya tanpa menampilkan ini dulu.
if ($penyakit_terbaik === null) {
    echo json_encode([
        "status" => "success",
        "diagnosa_pohon_id" => $diagnosa_pohon_id,
        "sehat" => true,
    ]);
} else {
    $stmtNama = mysqli_prepare($conn, "SELECT nama_penyakit FROM penyakit WHERE kode_penyakit = ?");
    mysqli_stmt_bind_param($stmtNama, "s", $penyakit_terbaik);
    mysqli_stmt_execute($stmtNama);
    $row = mysqli_fetch_assoc(mysqli_stmt_get_result($stmtNama));
    mysqli_stmt_close($stmtNama);

    echo json_encode([
        "status" => "success",
        "diagnosa_pohon_id" => $diagnosa_pohon_id,
        "sehat" => false,
        "kode_penyakit" => $penyakit_terbaik,
        "nama_penyakit" => $row['nama_penyakit'] ?? $penyakit_terbaik,
        "cf" => $cf_terbaik,
    ]);
}

mysqli_close($conn);