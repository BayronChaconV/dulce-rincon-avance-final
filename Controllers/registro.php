<?php
// Registro de clientes. Siempre se crea con el rol cliente
require_once __DIR__ . '/conexion.php';
solo_metodo('POST');

$nombre   = trim($_POST['nombre'] ?? '');
$correo   = trim($_POST['correo'] ?? '');
$telefono = trim($_POST['telefono'] ?? '');
$clave    = $_POST['password'] ?? '';
$clave2   = $_POST['password2'] ?? '';

if ($nombre === '' || $correo === '') {
    error_api('err_campos');
}
if (!filter_var($correo, FILTER_VALIDATE_EMAIL)) {
    error_api('err_correo');
}
if (strlen($clave) < 8 || $clave !== $clave2) {
    error_api('err_password');
}

try {
    $pdo = conectar();
    $st = $pdo->prepare('SELECT 1 FROM usuario WHERE correo = ?');
    $st->execute([$correo]);
    if ($st->fetch()) {
        error_api('err_correo_existe', 409);
    }
    $rol = $pdo->query("SELECT id_rol FROM rol WHERE nombre = 'cliente'")->fetchColumn();
    $ins = $pdo->prepare(
        'INSERT INTO usuario (nombre, correo, telefono, contrasena_hash, id_rol) VALUES (?, ?, ?, ?, ?)'
    );
    $ins->execute([
        mb_substr($nombre, 0, 80),
        mb_substr($correo, 0, 120),
        $telefono !== '' ? mb_substr($telefono, 0, 20) : null,
        password_hash($clave, PASSWORD_DEFAULT),
        $rol,
    ]);
    responder(['ok' => true]);
} catch (Throwable $e) {
    error_api('err_generico', 500);
}
