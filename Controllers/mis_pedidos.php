<?php
// Historial de pedidos del cliente con sesion iniciada
require_once __DIR__ . '/conexion.php';
$usuario = requiere_rol('cliente');
$idioma = idioma_valido($_GET['idioma'] ?? 'es');

try {
    $pdo = conectar();
    $st = $pdo->prepare(
        'SELECT p.id_pedido AS id, p.fecha, p.estado, p.notas,
                SUM(d.cantidad * d.precio_unitario) AS total
           FROM pedido p JOIN detalle_pedido d ON d.id_pedido = p.id_pedido
          WHERE p.id_usuario = ?
          GROUP BY p.id_pedido, p.fecha, p.estado, p.notas
          ORDER BY p.fecha DESC, p.id_pedido DESC'
    );
    $st->execute([$usuario['id']]);
    $pedidos = $st->fetchAll();

    $det = $pdo->prepare(
        'SELECT d.id_pedido, d.cantidad, d.precio_unitario, pt.nombre
           FROM detalle_pedido d
           JOIN producto_traduccion pt ON pt.id_producto = d.id_producto AND pt.codigo_idioma = ?
          WHERE d.id_pedido = ?'
    );
    foreach ($pedidos as &$p) {
        $p['total'] = (float)$p['total'];
        $det->execute([$idioma, $p['id']]);
        $p['lineas'] = $det->fetchAll();
    }
    responder(['ok' => true, 'pedidos' => $pedidos]);
} catch (Throwable $e) {
    error_api('err_generico', 500);
}
