<?php
//auth login ke DB
$dbHost = "localhost";
$dbUser = "root";
$dbPassword = "";
$dbName = "db_diagnosacabai_cf";

//koneksi ke DB
$conn = mysqli_connect($dbHost, $dbUser, $dbPassword, $dbName);

//cek koneksi
if (!$conn) {
    die(json_encode([
        "status" => "error",
        "message" => "status gagal: " . mysqli_connect_error()
    ]));
}
