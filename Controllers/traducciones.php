<?php
// Devuelve todos los textos de la interfaz en el idioma pedido: clave: texto
require_once __DIR__ . '/conexion.php';
$idioma = idioma_valido($_GET['idioma'] ?? 'es');
try {
    $st = conectar()->prepare('SELECT clave, texto FROM traduccion WHERE codigo_idioma = ?');
    $st->execute([$idioma]);
    $textos = [];
    foreach ($st as $f) {
        $textos[$f['clave']] = $f['texto'];
    }
    // La configuracion del negocio (telefono, correo) no depende del idioma
    foreach (conectar()->query('SELECT clave, valor FROM configuracion_negocio') as $f) {
        $textos['cfg_' . $f['clave']] = $f['valor'];
    }
    responder(['ok' => true, 'idioma' => $idioma, 'textos' => $textos]);
} catch (Throwable $e) {
    error_api('err_generico', 500);
}
