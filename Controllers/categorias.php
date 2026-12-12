<?php
require_once __DIR__ . '/conexion.php';
$idioma = idioma_valido($_GET['idioma'] ?? 'es');
try {
    $st = conectar()->prepare(
        'SELECT c.id_categoria AS id, c.slug, ct.nombre
           FROM categoria c
           JOIN categoria_traduccion ct ON ct.id_categoria = c.id_categoria AND ct.codigo_idioma = ?
          ORDER BY c.id_categoria'
    );
    $st->execute([$idioma]);
    responder(['ok' => true, 'categorias' => $st->fetchAll()]);
} catch (Throwable $e) {
    error_api('err_generico', 500);
}
