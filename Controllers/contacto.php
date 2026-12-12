<?php
// Guarda los mensajes del formulario de contacto (cualquier visitante puede enviarlos)
require_once __DIR__ . '/conexion.php';
solo_metodo('POST');

$nombre   = trim($_POST['nombre'] ?? '');
$correo   = trim($_POST['correo'] ?? '');
$telefono = trim($_POST['telefono'] ?? '');
$mensaje  = trim($_POST['mensaje'] ?? '');

if ($nombre === '' || $correo === '' || $mensaje === '') {
    error_api('err_campos');
}
if (!filter_var($correo, FILTER_VALIDATE_EMAIL)) {
    error_api('err_correo');
}

try {
    $ins = conectar()->prepare(
        'INSERT INTO mensaje_contacto (nombre, correo, telefono, mensaje) VALUES (?, ?, ?, ?)'
    );
    $ins->execute([
        mb_substr($nombre, 0, 80),
        mb_substr($correo, 0, 120),
        $telefono !== '' ? mb_substr($telefono, 0, 20) : null,
        mb_substr($mensaje, 0, 1000),
    ]);
    responder(['ok' => true]);
} catch (Throwable $e) {
    error_api('err_generico', 500);
}
