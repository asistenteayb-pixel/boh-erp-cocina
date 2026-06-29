<?php
require_once __DIR__ . '/../config/database.php';
require_once __DIR__ . '/../controllers/AuthController.php';

header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");

$db = (new Database())->getConnection();
$user = AuthController::validateToken($db);

if ($user) {
    echo json_encode(['status' => 'success', 'data' => $user]);
} else {
    http_response_code(401);
    echo json_encode(['status' => 'error', 'message' => 'No autorizado']);
}
