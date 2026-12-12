<?php
// Gestion de productos (solo administrador)
// GET  lista todos los productos con sus dos idiomas
// POST JSON accion: crear,editar,activar

require_once __DIR__ . '/conexion.php';
requiere_rol('administrador');
$pdo = conectar();

if ($_SERVER['REQUEST_METHOD'] === 'GET') {
    try {
        $filas = $pdo->query(
            'SELECT p.id_producto AS id, p.id_categoria, p.precio, p.imagen, p.destacado, p.activo,
                    pe.nombre AS nombre_es, pe.descripcion AS desc_es,
                    pn.nombre AS nombre_en, pn.descripcion AS desc_en
               FROM producto p
               JOIN producto_traduccion pe ON pe.id_producto = p.id_producto AND pe.codigo_idioma = "es"
               JOIN producto_traduccion pn ON pn.id_producto = p.id_producto AND pn.codigo_idioma = "en"
              ORDER BY p.id_producto'
        )->fetchAll();
        foreach ($filas as &$f) {
            $f['id'] = (int)$f['id'];
            $f['precio'] = (float)$f['precio'];
        }
        responder(['ok' => true, 'productos' => $filas]);
    } catch (Throwable $e) {
        error_api('err_generico', 500);
    }
}

solo_metodo('POST');
$d = entrada_json();
$accion = $d['accion'] ?? '';

try {
    if ($accion === 'activar') {
        $pdo->prepare('UPDATE producto SET activo = ? WHERE id_producto = ?')
            ->execute([!empty($d['activo']) ? 1 : 0, (int)($d['id'] ?? 0)]);
        responder(['ok' => true]);
    }

    if ($accion !== 'crear' && $accion !== 'editar') {
        error_api('err_generico');
    }

    $cat    = (int)($d['id_categoria'] ?? 0);
    $precio = (float)($d['precio'] ?? 0);
    $imagen = trim((string)($d['imagen'] ?? ''));
    $dest   = !empty($d['destacado']) ? 1 : 0;
    $nes = trim((string)($d['nombre_es'] ?? '')); $des = trim((string)($d['desc_es'] ?? ''));
    $nen = trim((string)($d['nombre_en'] ?? '')); $den = trim((string)($d['desc_en'] ?? ''));
    if ($cat <= 0 || $precio < 0 || $nes === '' || $nen === '' || $des === '' || $den === '') {
        error_api('err_campos');
    }
    // imagen ruta local
    if ($imagen !== '' && !preg_match('#^img/[A-Za-z0-9._-]+$#', $imagen)) {
        error_api('err_campos');
    }

    $pdo->beginTransaction();
    if ($accion === 'crear') {
        $pdo->prepare('INSERT INTO producto (id_categoria, precio, imagen, destacado) VALUES (?,?,?,?)')
            ->execute([$cat, $precio, ($imagen !== '' ? $imagen : 'img/hero.jpg'), $dest]);
        $id = (int)$pdo->lastInsertId();
    } else {
        $id = (int)($d['id'] ?? 0);
        $pdo->prepare('UPDATE producto SET id_categoria=?, precio=?, imagen=?, destacado=? WHERE id_producto=?')
            ->execute([$cat, $precio, ($imagen !== '' ? $imagen : 'img/hero.jpg'), $dest, $id]);
    }
    $tr = $pdo->prepare(
        'INSERT INTO producto_traduccion (id_producto, codigo_idioma, nombre, descripcion) VALUES (?,?,?,?)
         ON DUPLICATE KEY UPDATE nombre = VALUES(nombre), descripcion = VALUES(descripcion)'
    );
    $tr->execute([$id, 'es', mb_substr($nes, 0, 100), mb_substr($des, 0, 255)]);
    $tr->execute([$id, 'en', mb_substr($nen, 0, 100), mb_substr($den, 0, 255)]);
    $pdo->commit();
    responder(['ok' => true, 'id' => $id]);
} catch (Throwable $e) {
    if ($pdo->inTransaction()) { $pdo->rollBack(); }
    error_api('err_generico', 400);
}
