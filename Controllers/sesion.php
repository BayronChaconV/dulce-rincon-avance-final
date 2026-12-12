<?php
// Devuelve el usuario con sesion activa (o null) para que el cliente ajuste el menu
require_once __DIR__ . '/conexion.php';
$u = usuario_actual();
responder(['ok' => true, 'usuario' => $u]);
