<?php
require_once __DIR__ . '/conexion.php';
solo_metodo('POST');

$correo = trim($_POST['correo'] ?? '');
$clave  = $_POST['password'] ?? '';
if ($correo === '' || $clave === '') {
    error_api('err_campos');
}

try {
    $st = conectar()->prepare(
        'SELECT u.id_usuario, u.nombre, u.contrasena_hash, r.nombre AS rol
           FROM usuario u JOIN rol r ON r.id_rol = u.id_rol
          WHERE u.correo = ? AND u.activo = 1'
    );
    $st->execute([$correo]);
    $fila = $st->fetch();

    if (!$fila || !password_verify($clave, $fila['contrasena_hash'])) {
        error_api('err_credenciales', 401);
    }

    session_regenerate_id(true);
    $_SESSION['usuario'] = [
        'id'     => (int)$fila['id_usuario'],
        'nombre' => $fila['nombre'],
        'rol'    => $fila['rol'],
    ];
    responder(['ok' => true, 'usuario' => $_SESSION['usuario']]);
} catch (Throwable $e) {
    error_api('err_generico', 500);
}
