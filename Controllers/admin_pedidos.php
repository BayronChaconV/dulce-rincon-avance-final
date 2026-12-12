<?php
// Pedidos de todos los clientes (solo administrador)
// GET  lista; POST JSON {id, estado} cambia el estado

require_once __DIR__ . '/conexion.php';
requiere_rol('administrador');
$pdo = conectar();

try {
    if ($_SERVER['REQUEST_METHOD'] === 'POST') {
        $d = entrada_json();
        $estado = $d['estado'] ?? '';
        if (!in_array($estado, ['pendiente', 'confirmado', 'entregado', 'cancelado'], true)) {
            error_api('err_campos');
        }
        $pdo->prepare('UPDATE pedido SET estado = ? WHERE id_pedido = ?')->execute([$estado, (int)($d['id'] ?? 0)]);
        responder(['ok' => true]);
    }

    $idioma = idioma_valido($_GET['idioma'] ?? 'es');
    $pedidos = $pdo->query(
        'SELECT p.id_pedido AS id, p.fecha, p.estado, p.notas, u.nombre AS cliente, u.correo,
                SUM(d.cantidad * d.precio_unitario) AS total
           FROM pedido p
           JOIN usuario u ON u.id_usuario = p.id_usuario
           JOIN detalle_pedido d ON d.id_pedido = p.id_pedido
          GROUP BY p.id_pedido, p.fecha, p.estado, p.notas, u.nombre, u.correo
          ORDER BY p.fecha DESC, p.id_pedido DESC'
    )->fetchAll();
    $det = $pdo->prepare(
        'SELECT d.cantidad, d.precio_unitario, pt.nombre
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