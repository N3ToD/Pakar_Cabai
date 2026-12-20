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
    echo json_encode([
        "status" => "error",
        "message" => "Metode request tidak didukung.",
    ]);
    exit;
}

include 'koneksi.php';

$result = mysqli_query(
    $conn,
    "SELECT kode_gejala, nama_gejala FROM gejala ORDER BY kode_gejala"
);
if (!$result) {
    http_response_code(500);
    echo json_encode([
        "status" => "error",
        "message" => "Data gejala tidak dapat dimuat.",
    ]);
    exit;
}

$gejala = [];
while ($row = mysqli_fetch_assoc($result)) {
    $gejala[] = $row;
}

echo json_encode([
    "status" => "success",
    "gejala" => $gejala,
]);

mysqli_close($conn);
