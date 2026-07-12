<?php
//auth login ke DB
$host = "localhost";
$user = "root";
$password = "";
$database = "db_diagnosacabai";

//koneksi ke DB
$conn = mysqli_connect($host, $user, $password, $database);

//cek koneksi
if (!$conn) {
    die(json_encode([
        "status" => "error",
        "message" => "status gagal: " . mysqli_connect_error()
    ]));
}
