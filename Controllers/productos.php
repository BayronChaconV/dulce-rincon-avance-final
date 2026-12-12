<?php
// Catalogo publico. Parametros: idioma, categoria (id), destacados=1
require_once __DIR__ . '/conexion.php';
$idioma = idioma_valido($_GET['idioma'] ?? 'es');
$sql = 'SELECT p.id_producto AS id, p.precio, p.imagen, p.destacado,
               c.id_categoria AS id_categoria, ct.nombre AS categoria,
               pt.nombre, pt.descripcion
          FROM producto p
          JOIN categoria c ON c.id_categoria = p.id_categoria
          JOIN categoria_traduccion ct ON ct.id_categoria = c.id_categoria AND ct.codigo_idioma = :idioma
          JOIN producto_traduccion pt ON pt.id_producto = p.id_producto AND pt.codigo_idioma = :idioma2
         WHERE p.activo = 1';
$params = [':idioma' => $idioma, ':idioma2' => $idioma];

if (!empty($_GET['categoria'])) {
    $sql .= ' AND p.id_categoria = :cat';
    $params[':cat'] = (int)$_GET['categoria'];
}
if (!empty($_GET['destacados'])) {
    $sql .= ' AND p.destacado = 1';
}
$sql .= ' ORDER BY p.id_producto';

try {
    $st = conectar()->prepare($sql);
    $st->execute($params);
    $filas = $st->fetchAll();
    foreach ($filas as &$f) {
        $f['id'] = (int)$f['id'];
        $f['precio'] = (float)$f['precio'];
    }
    responder(['ok' => true, 'productos' => $filas]);
} catch (Throwable $e) {
    error_api('err_generico', 500);
}
