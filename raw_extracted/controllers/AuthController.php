<?php
require_once __DIR__ . '/../config/database.php';
require_once __DIR__ . '/../models/Usuario.php';

class AuthController {
    public function login() {
        header("Access-Control-Allow-Origin: *");
        header("Content-Type: application/json; charset=UTF-8");
        header("Access-Control-Allow-Methods: POST, OPTIONS");
        header("Access-Control-Max-Age: 3600");
        header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");

        if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
            http_response_code(200);
            exit;
        }

        $data = json_decode(file_get_contents("php://input"));

        if (!empty($data->usuario_login) && !empty($data->pwd)) {
            $database = new Database();
            $db = $database->getConnection();
            $usuario = new Usuario($db);

            $user = $usuario->login($data->usuario_login, $data->pwd);

            if ($user) {
                $token = bin2hex(random_bytes(32));
                $expires = date('Y-m-d H:i:s', strtotime('+24 hours'));

                $stmt = $db->prepare("INSERT INTO sessions (user_id, token, expires_at) VALUES (:uid, :token, :expires)");
                $stmt->execute([':uid' => $user['id_usuario'], ':token' => $token, ':expires' => $expires]);

                http_response_code(200);
                echo json_encode([
                    "status" => "success",
                    "data" => $user,
                    "token" => $token
                ]);
            } else {
                http_response_code(401);
                echo json_encode(["status" => "error", "message" => "Credenciales incorrectas o usuario inactivo."]);
            }
        } else {
            http_response_code(400);
            echo json_encode(["status" => "error", "message" => "Datos incompletos."]);
        }
    }

    public function logout() {
        header("Content-Type: application/json; charset=UTF-8");
        $headers = getallheaders();
        $token = str_replace('Bearer ', '', $headers['Authorization'] ?? '');

        if ($token) {
            $database = new Database();
            $db = $database->getConnection();
            $stmt = $db->prepare("DELETE FROM sessions WHERE token = :token");
            $stmt->execute([':token' => $token]);
        }

        echo json_encode(["status" => "success", "message" => "Sesion cerrada."]);
    }

    public static function validateToken($db) {
        $headers = getallheaders();
        $token = str_replace('Bearer ', '', $headers['Authorization'] ?? '');

        if (!$token) {
            return null;
        }

        $stmt = $db->prepare("SELECT s.user_id, u.* FROM sessions s 
                              JOIN usuarios u ON s.user_id = u.id_usuario 
                              WHERE s.token = :token AND s.expires_at > NOW() 
                              LIMIT 1");
        $stmt->execute([':token' => $token]);
        $user = $stmt->fetch(PDO::FETCH_ASSOC);

        if ($user) {
            $stmt = $db->prepare("UPDATE sessions SET expires_at = DATE_ADD(NOW(), INTERVAL 24 HOUR) WHERE token = :token");
            $stmt->execute([':token' => $token]);
            unset($user['pass'], $user['pwd']);
            return $user;
        }

        return null;
    }
}
