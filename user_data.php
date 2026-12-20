<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Authorization");
header("Content-Type: application/json; charset=utf-8");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit;
}

if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
    http_response_code(405);
    echo json_encode(["status" => "error", "message" => "Metode request tidak didukung."]);
    exit;
}

include 'koneksi.php';

$userId = filter_var($_GET['user_id'] ?? null, FILTER_VALIDATE_INT);
if ($userId === false || $userId <= 0) {
    http_response_code(400);
    echo json_encode(["status" => "error", "message" => "user_id wajib diisi."]);
    exit;
}

$profileStmt = mysqli_prepare(
    $conn,
    "SELECT id, nama, usia FROM users WHERE id = ? AND role = 'user'"
);
mysqli_stmt_bind_param($profileStmt, "i", $userId);
mysqli_stmt_execute($profileStmt);
$profile = mysqli_fetch_assoc(mysqli_stmt_get_result($profileStmt));
mysqli_stmt_close($profileStmt);

if (!$profile) {
    http_response_code(404);
    echo json_encode(["status" => "error", "message" => "Pengguna tidak ditemukan."]);
    exit;
}

$blockStmt = mysqli_prepare(
    $conn,
    "SELECT kode_blok
     FROM diagnosa_blok
     WHERE user_id = ?
     ORDER BY created_at DESC
     LIMIT 1"
);
mysqli_stmt_bind_param($blockStmt, "i", $userId);
mysqli_stmt_execute($blockStmt);
$lastBlock = mysqli_fetch_assoc(mysqli_stmt_get_result($blockStmt));
mysqli_stmt_close($blockStmt);

$historyStmt = mysqli_prepare(
    $conn,
    "SELECT b.id, b.kode_blok, b.created_at, b.cf_blok,
            b.persen_terinfeksi, b.tingkat, p.nama_penyakit
     FROM diagnosa_blok b
     LEFT JOIN penyakit p ON p.kode_penyakit = b.kode_penyakit
     WHERE b.user_id = ?
     ORDER BY b.created_at DESC"
);
mysqli_stmt_bind_param($historyStmt, "i", $userId);
mysqli_stmt_execute($historyStmt);
$historyResult = mysqli_stmt_get_result($historyStmt);

$historyByDate = [];
while ($row = mysqli_fetch_assoc($historyResult)) {
    $timestamp = strtotime($row['created_at']);
    $dateKey = date('Y-m-d', $timestamp);
    $dateLabel = date('j M Y', $timestamp);
    $timeLabel = date('H.i', $timestamp);

    if (!isset($historyByDate[$dateKey])) {
        $historyByDate[$dateKey] = [
            "date" => $dateLabel,
            "blocks" => [],
        ];
    }

    $historyByDate[$dateKey]['blocks'][] = [
        "name" => "Blok " . $row['kode_blok'],
        "records" => [
            [
                "time" => $timeLabel,
                "result" => $row['nama_penyakit'] ?: "Blok Sehat",
                "confidence" => $row['cf_blok'] !== null
                    ? (int) round((float) $row['cf_blok'] * 100)
                    : 100,
            ],
        ],
    ];
}
mysqli_stmt_close($historyStmt);

$history = array_values($historyByDate);

echo json_encode([
    "status" => "success",
    "profile" => [
        "id" => (int) $profile['id'],
        "name" => $profile['nama'],
        "age" => $profile['usia'] !== null ? (int) $profile['usia'] : null,
        "work_block" => $lastBlock ? "Blok " . $lastBlock['kode_blok'] : "-",
    ],
    "history" => $history,
]);

mysqli_close($conn);
