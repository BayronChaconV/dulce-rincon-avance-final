<?php
// Utilidades compartidas por todos los controladores
require_once __DIR__ . '/config.php';

if (session_status() === PHP_SESSION_NONE) {
    session_set_cookie_params(['httponly' => true, 'samesite' => 'Lax']);
    session_start();
}

header('Content-Type: application/json; charset=utf-8');

function conectar(): PDO {
    static $pdo = null;
    if ($pdo === null) {
        $dsn = 'mysql:host=' . DB_HOST . ';port=' . DB_PORT . ';dbname=' . DB_NAME . ';charset=utf8mb4';
        $pdo = new PDO($dsn, DB_USER, DB_PASS, [
            PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
            PDO::ATTR_EMULATE_PREPARES   => false,
        ]);
    }
    return $pdo;
}

function responder($datos, int $codigo = 200): void {
    http_response_code($codigo);
    echo json_encode($datos, JSON_UNESCAPED_UNICODE);
    exit;
}

function error_api(string $claveError, int $codigo = 400): void {
    responder(['ok' => false, 'error' => $claveError], $codigo);
}

function idioma_valido(?string $idioma): string {
    return in_array($idioma, ['es', 'en'], true) ? $idioma : 'es';
}

function usuario_actual(): ?array {
    return $_SESSION['usuario'] ?? null;
}

// Autenticacion + autorizacion por rol. Si no cumple, responde 401/403 y termina
function requiere_rol(string $rol): array {
    $u = usuario_actual();
    if (!$u) {
        error_api('err_permiso', 401);
    }
    if ($u['rol'] !== $rol) {
        error_api('err_permiso', 403);
    }
    return $u;
}

function entrada_json(): array {
    $crudo = file_get_contents('php://input');
    $datos = json_decode($crudo, true);
    return is_array($datos) ? $datos : [];
}

function solo_metodo(string $metodo): void {
    if ($_SERVER['REQUEST_METHOD'] !== $metodo) {
        error_api('err_generico', 405);
    }
}
