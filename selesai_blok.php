<?php
// selesai_blok.php
// Dipanggil SEKALI setelah semua pohon dalam satu blok selesai diperiksa.
// Mengagregasi hasil per pohon menjadi satu analisis keseluruhan blok,
// lalu menyimpannya ke diagnosa_blok.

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
$diagnosa_blok_id = isset($input['diagnosa_blok_id']) ? (int) $input['diagnosa_blok_id'] : 0;

if ($diagnosa_blok_id <= 0) {
    http_response_code(400);
    echo json_encode(["status" => "error", "message" => "diagnosa_blok_id wajib diisi."]);
    exit;
}

// 1. Ambil data blok
$stmtBlok = mysqli_prepare($conn, "SELECT kode_blok, jumlah_pohon FROM diagnosa_blok WHERE id = ?");
mysqli_stmt_bind_param($stmtBlok, "i", $diagnosa_blok_id);
mysqli_stmt_execute($stmtBlok);
$blok = mysqli_fetch_assoc(mysqli_stmt_get_result($stmtBlok));
mysqli_stmt_close($stmtBlok);

if (!$blok) {
    http_response_code(404);
    echo json_encode(["status" => "error", "message" => "Blok tidak ditemukan."]);
    exit;
}

// 2. Ambil penyakit dengan CF tertinggi untuk tiap pohon di blok ini
//    (pohon tanpa baris di hasil_diagnosa_pohon dianggap sehat).
$query = "
    SELECT p.nomor_pohon, h.kode_penyakit, h.cf_hasil, pk.nama_penyakit
    FROM diagnosa_pohon p
    LEFT JOIN hasil_diagnosa_pohon h ON h.diagnosa_pohon_id = p.id
        AND h.cf_hasil = (
            SELECT MAX(h2.cf_hasil) FROM hasil_diagnosa_pohon h2
            WHERE h2.diagnosa_pohon_id = p.id
        )
    LEFT JOIN penyakit pk ON pk.kode_penyakit = h.kode_penyakit
    WHERE p.diagnosa_blok_id = ?
    ORDER BY p.nomor_pohon ASC
";
$stmt = mysqli_prepare($conn, $query);
mysqli_stmt_bind_param($stmt, "i", $diagnosa_blok_id);
mysqli_stmt_execute($stmt);
$result = mysqli_stmt_get_result($stmt);

$detail_pohon = [];
$hitung_penyakit = [];  // kode_penyakit => jumlah pohon terinfeksi penyakit ini
$cf_per_penyakit = [];  // kode_penyakit => [cf, cf, ...]
$jumlah_terinfeksi = 0;

while ($row = mysqli_fetch_assoc($result)) {
    $sehat = $row['kode_penyakit'] === null;
    $detail_pohon[] = [
        "nomor_pohon" => (int) $row['nomor_pohon'],
        "sehat" => $sehat,
        "kode_penyakit" => $row['kode_penyakit'],
        "nama_penyakit" => $row['nama_penyakit'],
        "cf" => $row['cf_hasil'] !== null ? (float) $row['cf_hasil'] : null,
    ];
    if (!$sehat) {
        $jumlah_terinfeksi++;
        $hitung_penyakit[$row['kode_penyakit']] = ($hitung_penyakit[$row['kode_penyakit']] ?? 0) + 1;
        $cf_per_penyakit[$row['kode_penyakit']][] = (float) $row['cf_hasil'];
    }
}
mysqli_stmt_close($stmt);

$jumlah_pohon = (int) $blok['jumlah_pohon'];
$persen_terinfeksi = $jumlah_pohon > 0 ? round(($jumlah_terinfeksi / $jumlah_pohon) * 100, 2) : 0;

// 3. Penyakit dominan blok = penyakit dengan jumlah pohon terbanyak;
//    jika seri, menang yang rata-rata CF-nya lebih tinggi.
$kode_dominan = null;
$cf_blok = null;
$jumlah_dominan = 0;
foreach ($hitung_penyakit as $kode_penyakit => $jumlah) {
    $rata_cf = array_sum($cf_per_penyakit[$kode_penyakit]) / count($cf_per_penyakit[$kode_penyakit]);
    if ($jumlah > $jumlah_dominan || ($jumlah == $jumlah_dominan && $rata_cf > $cf_blok)) {
        $jumlah_dominan = $jumlah;
        $kode_dominan = $kode_penyakit;
        $cf_blok = round($rata_cf, 4);
    }
}

// 4. Tingkat keparahan blok berdasarkan persentase pohon terinfeksi
if ($persen_terinfeksi == 0) {
    $tingkat = 'sehat';
} elseif ($persen_terinfeksi <= 30) {
    $tingkat = 'ringan';
} elseif ($persen_terinfeksi <= 60) {
    $tingkat = 'sedang';
} else {
    $tingkat = 'berat';
}

// 5. Ambil nama & solusi penyakit dominan (jika blok tidak sehat)
if ($kode_dominan !== null) {
    $stmtPy = mysqli_prepare($conn, "SELECT nama_penyakit, solusi FROM penyakit WHERE kode_penyakit = ?");
    mysqli_stmt_bind_param($stmtPy, "s", $kode_dominan);
    mysqli_stmt_execute($stmtPy);
    $py = mysqli_fetch_assoc(mysqli_stmt_get_result($stmtPy));
    mysqli_stmt_close($stmtPy);
    $nama_penyakit = $py['nama_penyakit'] ?? $kode_dominan;
    $solusi = $py['solusi'] ?? '-';
} else {
    $nama_penyakit = "Blok Sehat";
    $solusi = "Pertahankan pola perawatan, pemupukan berkala, dan penyiraman yang teratur.";
}

// 6. Simpan hasil analisis blok
$stmtUpdate = mysqli_prepare(
    $conn,
    "UPDATE diagnosa_blok SET kode_penyakit = ?, cf_blok = ?, persen_terinfeksi = ?, tingkat = ? WHERE id = ?"
);
mysqli_stmt_bind_param($stmtUpdate, "sddsi", $kode_dominan, $cf_blok, $persen_terinfeksi, $tingkat, $diagnosa_blok_id);
mysqli_stmt_execute($stmtUpdate);
mysqli_stmt_close($stmtUpdate);

echo json_encode([
    "status" => "success",
    "diagnosa_blok_id" => $diagnosa_blok_id,
    "kode_blok" => $blok['kode_blok'],
    "jumlah_pohon" => $jumlah_pohon,
    "jumlah_terinfeksi" => $jumlah_terinfeksi,
    "persen_terinfeksi" => $persen_terinfeksi,
    "tingkat" => $tingkat,
    "kode_penyakit" => $kode_dominan,
    "nama_penyakit" => $nama_penyakit,
    "cf_blok" => $cf_blok,
    "solusi" => $solusi,
    "detail_pohon" => $detail_pohon,
]);

mysqli_close($conn);