<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Authorization");
header("Content-Type: application/json; charset=utf-8");

function login_response($status_code, $body)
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
    login_response(405, [
        "status" => "error",
        "message" => "Metode request tidak didukung.",
    ]);
}

include 'koneksi.php';

$input = json_decode(file_get_contents('php://input'), true);
$input = is_array($input) ? $input : [];
$username = isset($input['username']) && is_string($input['username'])
    ? trim($input['username'])
    : '';
$password = isset($input['password']) && is_string($input['password'])
    ? $input['password']
    : '';
$role = isset($input['role']) && is_string($input['role'])
    ? $input['role']
    : '';

if ($username === '' || $password === '' || !in_array($role, ['user', 'admin'], true)) {
    login_response(400, [
        "status" => "error",
        "message" => "Username, password, dan role yang valid wajib diisi.",
    ]);
}

$stmt = mysqli_prepare(
    $conn,
    "SELECT id, nama, username, password, role FROM users WHERE username = ? LIMIT 1"
);
if (!$stmt) {
    login_response(500, [
        "status" => "error",
        "message" => "Login tidak dapat diproses.",
    ]);
}

try {
    mysqli_stmt_bind_param($stmt, "s", $username);
    mysqli_stmt_execute($stmt);
    mysqli_stmt_bind_result($stmt, $id, $nama, $storedUsername, $storedPassword, $storedRole);
    $userFound = mysqli_stmt_fetch($stmt);
    mysqli_stmt_close($stmt);
} catch (mysqli_sql_exception $error) {
    mysqli_stmt_close($stmt);
    login_response(500, [
        "status" => "error",
        "message" => "Login tidak dapat diproses.",
    ]);
}

if (!$userFound) {
    login_response(401, [
        "status" => "error",
        "message" => "Username tidak ditemukan.",
    ]);
}

if ($storedRole !== $role) {
    login_response(401, [
        "status" => "error",
        "message" => "Akun ini bukan akun " . $role . ".",
    ]);
}

if (!password_verify($password, $storedPassword) && $password !== $storedPassword) {
    login_response(401, [
        "status" => "error",
        "message" => "Password salah.",
    ]);
}

$updateStmt = mysqli_prepare($conn, "UPDATE users SET last_login = NOW() WHERE id = ?");
if (!$updateStmt) {
    login_response(500, [
        "status" => "error",
        "message" => "Login tidak dapat diproses.",
    ]);
}
try {
    mysqli_stmt_bind_param($updateStmt, "i", $id);
    mysqli_stmt_execute($updateStmt);
    mysqli_stmt_close($updateStmt);
} catch (mysqli_sql_exception $error) {
    mysqli_stmt_close($updateStmt);
    login_response(500, [
        "status" => "error",
        "message" => "Login tidak dapat diproses.",
    ]);
}

echo json_encode([
    "status" => "success",
    "id" => (int) $id,
    "nama" => $nama,
    "role" => $storedRole,
]);

mysqli_close($conn);
