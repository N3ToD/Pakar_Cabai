<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Authorization");
header("Content-Type: application/json; charset=utf-8");

function create_admin_response($status_code, $body)
{
    http_response_code($status_code);
    echo json_encode($body);
    exit;
}

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit;
}

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    create_admin_response(405, [
        "status" => "error",
        "message" => "Metode request tidak didukung.",
    ]);
}

$input = json_decode(file_get_contents('php://input'), true);
$input = is_array($input) ? $input : [];
$adminId = isset($input['admin_id'])
    ? filter_var($input['admin_id'], FILTER_VALIDATE_INT)
    : null;
$adminPassword = isset($input['admin_password']) && is_string($input['admin_password'])
    ? $input['admin_password']
    : '';
$nama = isset($input['nama']) && is_string($input['nama'])
    ? trim($input['nama'])
    : '';
$username = isset($input['username']) && is_string($input['username'])
    ? trim($input['username'])
    : '';
$password = isset($input['password']) && is_string($input['password'])
    ? $input['password']
    : '';
$usiaValue = $input['usia'] ?? null;
$usia = $usiaValue === null || $usiaValue === ''
    ? null
    : filter_var($usiaValue, FILTER_VALIDATE_INT);
$hasAdminId = $adminId !== null && $adminId !== false;

if ($adminId === false || ($hasAdminId && $adminId <= 0) ||
    $hasAdminId !== ($adminPassword !== '') ||
    $nama === '' || $username === '' || $password === '') {
    create_admin_response(400, [
        "status" => "error",
        "message" => "Data akun tidak lengkap atau tidak valid.",
    ]);
}

if ($usia === false || ($usia !== null && ($usia < 0 || $usia > 255))) {
    create_admin_response(400, [
        "status" => "error",
        "message" => "Usia harus berupa angka antara 0 dan 255.",
    ]);
}

if (strlen($nama) > 100 || strlen($username) > 50) {
    create_admin_response(400, [
        "status" => "error",
        "message" => "Nama maksimal 100 karakter dan username maksimal 50 karakter.",
    ]);
}

include 'koneksi.php';

if ($hasAdminId) {
    $adminStmt = mysqli_prepare(
        $conn,
        "SELECT password FROM users WHERE id = ? AND role = 'admin' LIMIT 1"
    );
    if (!$adminStmt) {
        create_admin_response(500, [
            "status" => "error",
            "message" => "Pembuatan akun tidak dapat diproses.",
        ]);
    }
    mysqli_stmt_bind_param($adminStmt, "i", $adminId);
    mysqli_stmt_execute($adminStmt);
    mysqli_stmt_bind_result($adminStmt, $storedAdminPassword);
    $adminFound = mysqli_stmt_fetch($adminStmt);
    mysqli_stmt_close($adminStmt);

    if (!$adminFound ||
        (!password_verify($adminPassword, $storedAdminPassword) &&
            !hash_equals($storedAdminPassword, $adminPassword))) {
        create_admin_response(403, [
            "status" => "error",
            "message" => "Verifikasi admin gagal. Periksa kembali password Anda.",
        ]);
    }
} else {
    $lockResult = mysqli_query(
        $conn,
        "SELECT GET_LOCK(CONCAT(DATABASE(), ':bootstrap_admin'), 10) AS acquired"
    );
    $lock = $lockResult ? mysqli_fetch_assoc($lockResult) : null;
    if (!$lock || (int) $lock['acquired'] !== 1) {
        create_admin_response(503, [
            "status" => "error",
            "message" => "Pendaftaran admin pertama sedang sibuk. Coba lagi.",
        ]);
    }

    $existingAdminResult = mysqli_query(
        $conn,
        "SELECT id FROM users WHERE role = 'admin' LIMIT 1"
    );
    if (!$existingAdminResult) {
        create_admin_response(500, [
            "status" => "error",
            "message" => "Pendaftaran admin tidak dapat diproses.",
        ]);
    }
    if (mysqli_num_rows($existingAdminResult) > 0) {
        create_admin_response(409, [
            "status" => "error",
            "message" => "Admin sudah terdaftar. Admin tambahan dibuat melalui dashboard.",
        ]);
    }
}

$passwordHash = password_hash($password, PASSWORD_DEFAULT);
$insertStmt = mysqli_prepare(
    $conn,
    "INSERT INTO users (nama, username, password, role, usia, created_at, last_login)
     VALUES (?, ?, ?, 'admin', ?, NOW(), NULL)"
);
if (!$insertStmt) {
    create_admin_response(500, [
        "status" => "error",
        "message" => "Pembuatan akun tidak dapat diproses.",
    ]);
}

mysqli_stmt_bind_param($insertStmt, "sssi", $nama, $username, $passwordHash, $usia);
try {
    $inserted = mysqli_stmt_execute($insertStmt);
} catch (mysqli_sql_exception $error) {
    if ($error->getCode() === 1062) {
        mysqli_stmt_close($insertStmt);
        create_admin_response(409, [
            "status" => "error",
            "message" => "Username sudah dipakai.",
        ]);
    }

    mysqli_stmt_close($insertStmt);
    create_admin_response(500, [
        "status" => "error",
        "message" => "Pembuatan akun tidak dapat diproses.",
    ]);
}

if (!$inserted) {
    mysqli_stmt_close($insertStmt);
    create_admin_response(500, [
        "status" => "error",
        "message" => "Pembuatan akun tidak dapat diproses.",
    ]);
}

mysqli_stmt_close($insertStmt);
mysqli_close($conn);

create_admin_response(201, ["status" => "success"]);
