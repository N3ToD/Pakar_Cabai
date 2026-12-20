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

$petaniResult = mysqli_query($conn, "SELECT COUNT(*) AS total FROM users WHERE role = 'user'");
$petaniRow = $petaniResult ? mysqli_fetch_assoc($petaniResult) : null;

$deteksiResult = mysqli_query(
    $conn,
    "SELECT COUNT(*) AS total FROM diagnosa_blok"
);
$deteksiRow = $deteksiResult ? mysqli_fetch_assoc($deteksiResult) : null;

$farmers = [];
$farmerQuery = "
    SELECT u.id, u.nama, u.usia, u.created_at
    FROM users u
    WHERE u.role = 'user'
    ORDER BY u.created_at DESC
    LIMIT 10
";
$farmerResult = mysqli_query($conn, $farmerQuery);
if ($farmerResult) {
    while ($row = mysqli_fetch_assoc($farmerResult)) {
        $farmers[] = [
            "id" => (int) $row['id'],
            "name" => $row['nama'],
            "location" => $row['usia'] !== null ? "Usia " . (int) $row['usia'] . " tahun" : "Petani Cabai",
            "created_at" => $row['created_at'],
        ];
    }
}

$logs = [];
$logQuery = "
    SELECT b.id, b.created_at, u.nama AS nama_petani, b.kode_blok,
           p.nama_penyakit, b.cf_blok, b.persen_terinfeksi,
           b.tingkat, b.jumlah_pohon
    FROM diagnosa_blok b
    JOIN users u ON u.id = b.user_id
    LEFT JOIN penyakit p ON p.kode_penyakit = b.kode_penyakit
    ORDER BY b.created_at DESC
    LIMIT 50
";
$logResult = mysqli_query($conn, $logQuery);
if ($logResult) {
    while ($row = mysqli_fetch_assoc($logResult)) {
        $logs[] = [
            "id" => (int) $row['id'],
            "name" => $row['nama_petani'],
            "disease" => $row['nama_penyakit'] ?: "Blok Sehat",
            "confidence" => $row['cf_blok'] !== null ? (int) round((float) $row['cf_blok'] * 100) : 100,
            "note" => "Blok " . $row['kode_blok'] . " dengan " .
                (int) $row['jumlah_pohon'] . " pohon, tingkat " . $row['tingkat'] .
                " (" . (float) $row['persen_terinfeksi'] . "% terinfeksi).",
            "created_at" => $row['created_at'],
        ];
    }
}

echo json_encode([
    "status" => "success",
    "petani_count" => (int) ($petaniRow['total'] ?? 0),
    "deteksi_count" => (int) ($deteksiRow['total'] ?? 0),
    "farmers" => $farmers,
    "logs" => $logs,
]);

mysqli_close($conn);
