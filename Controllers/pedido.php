<?php
// Registra un pedido (transacion: encabezado+lineas, todo o nada)
// Solo el rol cliente puede hacer pedidos. Los precios se leen de la BD, no del navegador
require_once __DIR__ . '/conexion.php';
solo_metodo('POST');
$usuario = requiere_rol('cliente');

$datos = entrada_json();
$items = $datos['items'] ?? [];
$notas = trim((string)($datos['notas'] ?? ''));
if (!is_array($items) || count($items) === 0) {
    error_api('err_campos');
}

$pdo = conectar();
try {
    $pdo->beginTransaction();

    $ped = $pdo->prepare('INSERT INTO pedido (id_usuario, notas) VALUES (?, ?)');
    $ped->execute([$usuario['id'], $notas !== '' ? mb_substr($notas, 0, 255) : null]);
    $idPedido = (int)$pdo->lastInsertId();

    $buscar = $pdo->prepare('SELECT precio FROM producto WHERE id_producto = ? AND activo = 1');
    $linea  = $pdo->prepare(
        'INSERT INTO detalle_pedido (id_pedido, id_producto, cantidad, precio_unitario) VALUES (?, ?, ?, ?)
         ON DUPLICATE KEY UPDATE cantidad = cantidad + VALUES(cantidad)'
    );
    $total = 0.0;
    foreach ($items as $it) {
        $idProd = (int)($it['id'] ?? 0);
        $cant   = (int)($it['cantidad'] ?? 0);
        if ($idProd <= 0 || $cant <= 0 || $cant > 99) {
            throw new RuntimeException('item');
        }
        $buscar->execute([$idProd]);
        $precio = $buscar->fetchColumn();
        if ($precio === false) {
            throw new RuntimeException('item');
        }
        $linea->execute([$idPedido, $idProd, $cant, $precio]);
        $total += $cant * (float)$precio;
    }
    $pdo->commit();
    responder(['ok' => true, 'idPedido' => $idPedido, 'total' => $total]);
} catch (Throwable $e) {
    if ($pdo->inTransaction()) {
        $pdo->rollBack();
    }
    error_api('err_generico', 400);
}
