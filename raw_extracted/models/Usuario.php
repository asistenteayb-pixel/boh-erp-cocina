<?php
// models/Usuario.php

class Usuario {
    private $conn;
    private $table_name = "usuarios";

    public function __construct($db) {
        $this->conn = $db;
    }

    public function login($username, $password) {
        $query = "SELECT * FROM " . $this->table_name . " WHERE usuario_login = :username LIMIT 1";
        $stmt = $this->conn->prepare($query);
        $stmt->bindParam(':username', $username);
        $stmt->execute();

        $user = $stmt->fetch(PDO::FETCH_ASSOC);

        if ($user && $user['activo'] == 1) {
            $storedHash = $user['pass'] ?? '';
            $isValid = false;

            if (password_get_info($storedHash)['algo'] !== 0) {
                $isValid = password_verify($password, $storedHash);
            } else {
                $fallback = $user['pwd'] ?? '';
                $isValid = ($storedHash === $password || $fallback === $password);
                if ($isValid) {
                    $this->migratePassword($user['id_usuario'], $password);
                }
            }

            if ($isValid) {
                unset($user['pass'], $user['pwd']);
                return $user;
            }
        }
        return false;
    }

    private function migratePassword($id, $password) {
        $hash = password_hash($password, PASSWORD_BCRYPT);
        $query = "UPDATE " . $this->table_name . " SET pass = :hash, pwd = :hash WHERE id_usuario = :id";
        $stmt = $this->conn->prepare($query);
        $stmt->execute([':hash' => $hash, ':id' => $id]);
    }

    public function getAll() {
        $query = "SELECT * FROM " . $this->table_name . " ORDER BY nombre_completo";
        $stmt = $this->conn->prepare($query);
        $stmt->execute();
        return $stmt->fetchAll(PDO::FETCH_ASSOC);
    }

    public function create($data) {
        $query = "INSERT INTO " . $this->table_name . " (nombre_completo, usuario_login, pass, pwd, rol, area, turno_cocinero) 
                  VALUES (:nombre, :login, :pass, :pwd, :rol, :area, :turno)";
        $stmt = $this->conn->prepare($query);
        $pass = $data['pass'] ?? $data['pwd'] ?? '';
        $hash = password_hash($pass, PASSWORD_BCRYPT);
        return $stmt->execute([
            ':nombre' => $data['nombre_completo'],
            ':login' => $data['usuario_login'],
            ':pass' => $hash,
            ':pwd' => $hash,
            ':rol' => $data['rol'],
            ':area' => $data['area'] ?? null,
            ':turno' => $data['turno_cocinero'] ?? ($data['turno'] ?? null)
        ]);
    }

    public function update($id, $data) {
        $query = "UPDATE " . $this->table_name . " SET 
                    nombre_completo = :nombre, 
                    usuario_login = :login, 
                    rol = :rol, 
                    area = :area, 
                    turno_cocinero = :turno";
        
        $hasPassword = !empty($data['pass']) || !empty($data['pwd']);
        if ($hasPassword) {
            $query .= ", pass = :pass, pwd = :pwd";
        }
        $query .= " WHERE id_usuario = :id";

        $stmt = $this->conn->prepare($query);
        $params = [
            ':nombre' => $data['nombre_completo'],
            ':login' => $data['usuario_login'],
            ':rol' => $data['rol'],
            ':area' => $data['area'] ?? null,
            ':turno' => $data['turno_cocinero'] ?? ($data['turno'] ?? null),
            ':id' => $id
        ];
        if ($hasPassword) {
            $pass = $data['pass'] ?? $data['pwd'];
            $hash = password_hash($pass, PASSWORD_BCRYPT);
            $params[':pass'] = $hash;
            $params[':pwd'] = $hash;
        }
        return $stmt->execute($params);
    }

    public function toggleStatus($id, $activo) {
        $query = "UPDATE " . $this->table_name . " SET activo = :activo WHERE id_usuario = :id";
        $stmt = $this->conn->prepare($query);
        return $stmt->execute([':activo' => $activo, ':id' => $id]);
    }
}
?>
