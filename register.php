<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Authorization");
header("Content-Type: application/json; charset=utf-8");

function register_response($status_code, $body)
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
    register_response(405, [
        "status" => "error",
        "message" => "Metode request tidak didukung.",
    ]);
}

include 'koneksi.php';

$input = json_decode(file_get_contents('php://input'), true);
$input = is_array($input) ? $input : [];
$nama = isset($input['nama']) && is_string($input['nama'])
    ? trim($input['nama'])
    : '';
$username = isset($input['username']) && is_string($input['username'])
    ? trim($input['username'])
    : '';
$password = isset($input['password']) && is_string($input['password'])
    ? $input['password']
    : '';
$usia = filter_var($input['usia'] ?? null, FILTER_VALIDATE_INT);
$role = isset($input['role']) && is_string($input['role'])
    ? $input['role']
    : 'user';

if ($nama === '' || $username === '' || $password === '' || $usia === false || $usia < 0) {
    register_response(400, [
        "status" => "error",
        "message" => "Nama, username, password, dan usia yang valid wajib diisi.",
    ]);
}

if ($role !== 'user') {
    register_response(403, [
        "status" => "error",
        "message" => "Pendaftaran akun admin tidak diizinkan.",
    ]);
}

$checkStmt = mysqli_prepare($conn, "SELECT id FROM users WHERE username = ? LIMIT 1");
if (!$checkStmt) {
    register_response(500, [
        "status" => "error",
        "message" => "Pendaftaran tidak dapat diproses.",
    ]);
}
mysqli_stmt_bind_param($checkStmt, "s", $username);
mysqli_stmt_execute($checkStmt);
mysqli_stmt_store_result($checkStmt);
$usernameExists = mysqli_stmt_num_rows($checkStmt) > 0;
mysqli_stmt_close($checkStmt);

if ($usernameExists) {
    register_response(409, [
        "status" => "error",
        "message" => "Username sudah dipakai.",
    ]);
}

$passwordHash = password_hash($password, PASSWORD_DEFAULT);
$insertStmt = mysqli_prepare(
    $conn,
    "INSERT INTO users (nama, username, password, role, usia, created_at, last_login)
     VALUES (?, ?, ?, ?, ?, NOW(), NULL)"
);
if (!$insertStmt) {
    register_response(500, [
        "status" => "error",
        "message" => "Pendaftaran tidak dapat diproses.",
    ]);
}

mysqli_stmt_bind_param(
    $insertStmt,
    "ssssi",
    $nama,
    $username,
    $passwordHash,
    $role,
    $usia
);

try {
    $inserted = mysqli_stmt_execute($insertStmt);
} catch (mysqli_sql_exception $error) {
    if ($error->getCode() === 1062) {
        mysqli_stmt_close($insertStmt);
        register_response(409, [
            "status" => "error",
            "message" => "Username sudah dipakai.",
        ]);
    }

    mysqli_stmt_close($insertStmt);
    register_response(500, [
        "status" => "error",
        "message" => "Pendaftaran tidak dapat diproses.",
    ]);
}

if (!$inserted) {
    mysqli_stmt_close($insertStmt);
    register_response(500, [
        "status" => "error",
        "message" => "Pendaftaran tidak dapat diproses.",
    ]);
}

$newId = mysqli_insert_id($conn);
mysqli_stmt_close($insertStmt);
mysqli_close($conn);

register_response(201, [
    "status" => "success",
    "id" => (int) $newId,
]);
