<?php
// mulai_blok.php
// Memulai satu sesi diagnosa blok: membuat 1 baris diagnosa_blok
// dan N baris diagnosa_pohon (satu per pohon di blok ini).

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

$user_id       = isset($input['user_id']) ? (int) $input['user_id'] : 0;
$kode_blok     = isset($input['kode_blok']) ? trim($input['kode_blok']) : '';
$jumlah_pohon  = isset($input['jumlah_pohon']) ? (int) $input['jumlah_pohon'] : 0;

if ($user_id <= 0 || $kode_blok === '' || $jumlah_pohon < 5 || $jumlah_pohon > 10) {
    http_response_code(400);
    echo json_encode([
        "status" => "error",
        "message" => "user_id dan kode_blok wajib diisi, jumlah_pohon harus 5-10.",
    ]);
    exit;
}

mysqli_begin_transaction($conn);

try {
    // 1. Buat baris diagnosa_blok (hasil analisis diisi nanti oleh selesai_blok.php)
    $stmt = mysqli_prepare(
        $conn,
        "INSERT INTO diagnosa_blok (user_id, kode_blok, jumlah_pohon, tingkat, persen_terinfeksi)
         VALUES (?, ?, ?, 'sehat', 0)"
    );
    mysqli_stmt_bind_param($stmt, "isi", $user_id, $kode_blok, $jumlah_pohon);
    mysqli_stmt_execute($stmt);
    $diagnosa_blok_id = mysqli_insert_id($conn);
    mysqli_stmt_close($stmt);

    // 2. Buat satu baris diagnosa_pohon untuk tiap pohon di blok ini
    $pohon = [];
    $stmtPohon = mysqli_prepare(
        $conn,
        "INSERT INTO diagnosa_pohon (diagnosa_blok_id, nomor_pohon) VALUES (?, ?)"
    );
    for ($nomor = 1; $nomor <= $jumlah_pohon; $nomor++) {
        mysqli_stmt_bind_param($stmtPohon, "ii", $diagnosa_blok_id, $nomor);
        mysqli_stmt_execute($stmtPohon);
        $pohon[] = [
            "diagnosa_pohon_id" => mysqli_insert_id($conn),
            "nomor_pohon" => $nomor,
        ];
    }
    mysqli_stmt_close($stmtPohon);

    mysqli_commit($conn);

    echo json_encode([
        "status" => "success",
        "diagnosa_blok_id" => $diagnosa_blok_id,
        "kode_blok" => $kode_blok,
        "jumlah_pohon" => $jumlah_pohon,
        "pohon" => $pohon,
    ]);
} catch (Throwable $e) {
    mysqli_rollback($conn);
    http_response_code(500);
    echo json_encode([
        "status" => "error",
        "message" => "Gagal memulai blok: " . $e->getMessage(),
    ]);
}

mysqli_close($conn);