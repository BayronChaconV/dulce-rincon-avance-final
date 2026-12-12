/* Bayron Chacon Villalobos
Dulce Rincon  Proyecto final  Avance II */

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

CREATE DATABASE IF NOT EXISTS dulce_rincon
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE dulce_rincon;

DROP TABLE IF EXISTS mensaje_contacto;
DROP TABLE IF EXISTS detalle_pedido;
DROP TABLE IF EXISTS pedido;
DROP TABLE IF EXISTS producto_traduccion;
DROP TABLE IF EXISTS producto;
DROP TABLE IF EXISTS categoria_traduccion;
DROP TABLE IF EXISTS categoria;
DROP TABLE IF EXISTS traduccion;
DROP TABLE IF EXISTS idioma;
DROP TABLE IF EXISTS configuracion_negocio;
DROP TABLE IF EXISTS usuario;
DROP TABLE IF EXISTS rol;

CREATE TABLE rol (
  id_rol      TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre      VARCHAR(30) NOT NULL,
  PRIMARY KEY (id_rol),
  UNIQUE KEY uq_rol_nombre (nombre)
) ENGINE=InnoDB;

CREATE TABLE usuario (
  id_usuario      INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre          VARCHAR(80) NOT NULL,
  correo          VARCHAR(120) NOT NULL,
  telefono        VARCHAR(20) NULL,
  contrasena_hash VARCHAR(255) NOT NULL,
  id_rol          TINYINT UNSIGNED NOT NULL,
  fecha_registro  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  activo          TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (id_usuario),
  UNIQUE KEY uq_usuario_correo (correo),
  CONSTRAINT fk_usuario_rol FOREIGN KEY (id_rol) REFERENCES rol (id_rol)
) ENGINE=InnoDB;

CREATE TABLE idioma (
  codigo  CHAR(2) NOT NULL,
  nombre  VARCHAR(30) NOT NULL,
  PRIMARY KEY (codigo)
) ENGINE=InnoDB;

CREATE TABLE traduccion (
  id_traduccion  INT UNSIGNED NOT NULL AUTO_INCREMENT,
  codigo_idioma  CHAR(2) NOT NULL,
  clave          VARCHAR(60) NOT NULL,
  texto          TEXT NOT NULL,
  PRIMARY KEY (id_traduccion),
  UNIQUE KEY uq_traduccion (codigo_idioma, clave),
  CONSTRAINT fk_traduccion_idioma FOREIGN KEY (codigo_idioma) REFERENCES idioma (codigo)
) ENGINE=InnoDB;

CREATE TABLE categoria (
  id_categoria  TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
  slug          VARCHAR(30) NOT NULL,
  PRIMARY KEY (id_categoria),
  UNIQUE KEY uq_categoria_slug (slug)
) ENGINE=InnoDB;

CREATE TABLE categoria_traduccion (
  id_categoria   TINYINT UNSIGNED NOT NULL,
  codigo_idioma  CHAR(2) NOT NULL,
  nombre         VARCHAR(50) NOT NULL,
  PRIMARY KEY (id_categoria, codigo_idioma),
  CONSTRAINT fk_cattr_categoria FOREIGN KEY (id_categoria) REFERENCES categoria (id_categoria) ON DELETE CASCADE,
  CONSTRAINT fk_cattr_idioma FOREIGN KEY (codigo_idioma) REFERENCES idioma (codigo)
) ENGINE=InnoDB;

CREATE TABLE producto (
  id_producto   INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_categoria  TINYINT UNSIGNED NOT NULL,
  precio        DECIMAL(10,2) NOT NULL,
  imagen        VARCHAR(150) NOT NULL,
  destacado     TINYINT(1) NOT NULL DEFAULT 0,
  activo        TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (id_producto),
  CONSTRAINT fk_producto_categoria FOREIGN KEY (id_categoria) REFERENCES categoria (id_categoria),
  CONSTRAINT ck_producto_precio CHECK (precio >= 0)
) ENGINE=InnoDB;

CREATE TABLE producto_traduccion (
  id_producto    INT UNSIGNED NOT NULL,
  codigo_idioma  CHAR(2) NOT NULL,
  nombre         VARCHAR(100) NOT NULL,
  descripcion    VARCHAR(255) NOT NULL,
  PRIMARY KEY (id_producto, codigo_idioma),
  CONSTRAINT fk_prodtr_producto FOREIGN KEY (id_producto) REFERENCES producto (id_producto) ON DELETE CASCADE,
  CONSTRAINT fk_prodtr_idioma FOREIGN KEY (codigo_idioma) REFERENCES idioma (codigo)
) ENGINE=InnoDB;

-- Transacciones: un pedido y sus lineas se registran juntos 

CREATE TABLE pedido (
  id_pedido   INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_usuario  INT UNSIGNED NOT NULL,
  fecha       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  estado      ENUM('pendiente','confirmado','entregado','cancelado') NOT NULL DEFAULT 'pendiente',
  notas       VARCHAR(255) NULL,
  PRIMARY KEY (id_pedido),
  KEY idx_pedido_usuario (id_usuario),
  CONSTRAINT fk_pedido_usuario FOREIGN KEY (id_usuario) REFERENCES usuario (id_usuario)
) ENGINE=InnoDB;

CREATE TABLE detalle_pedido (
  id_pedido        INT UNSIGNED NOT NULL,
  id_producto      INT UNSIGNED NOT NULL,
  cantidad         SMALLINT UNSIGNED NOT NULL,
  precio_unitario  DECIMAL(10,2) NOT NULL,
  PRIMARY KEY (id_pedido, id_producto),
  CONSTRAINT fk_detalle_pedido FOREIGN KEY (id_pedido) REFERENCES pedido (id_pedido) ON DELETE CASCADE,
  CONSTRAINT fk_detalle_producto FOREIGN KEY (id_producto) REFERENCES producto (id_producto),
  CONSTRAINT ck_detalle_cantidad CHECK (cantidad > 0)
) ENGINE=InnoDB;

CREATE TABLE configuracion_negocio (
  clave  VARCHAR(40) NOT NULL,
  valor  VARCHAR(150) NOT NULL,
  PRIMARY KEY (clave)
) ENGINE=InnoDB;

CREATE TABLE mensaje_contacto (
  id_mensaje  INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre      VARCHAR(80) NOT NULL,
  correo      VARCHAR(120) NOT NULL,
  telefono    VARCHAR(20) NULL,
  mensaje     VARCHAR(1000) NOT NULL,
  fecha       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_mensaje)
) ENGINE=InnoDB;

SET FOREIGN_KEY_CHECKS = 1;

-- Datos iniciales

INSERT INTO rol (id_rol, nombre) VALUES (1, 'administrador'), (2, 'cliente');

INSERT INTO idioma (codigo, nombre) VALUES ('es', 'Español'), ('en', 'English');

INSERT INTO usuario (id_usuario, nombre, correo, telefono, contrasena_hash, id_rol) VALUES
  (1, 'Administrador Dulce Rincón', 'admin@dulcerincon.test', '2222-0000', '$2y$10$heDccv3l00DadUEjMVJ8UORe/OU8bCwjyn5aTZz4c9l0IIrzNMt1G', 1),
  (2, 'Cliente de Prueba', 'cliente@dulcerincon.test', '8888-0000', '$2y$10$Mcp/QtnV1pWO7cl9HjudUOaZlKuojt4DWnA.3zJI9fJ5TbJm.TE/C', 2);

INSERT INTO categoria (id_categoria, slug) VALUES (1, 'pasteles'), (2, 'galletas'), (3, 'postres');

INSERT INTO categoria_traduccion (id_categoria, codigo_idioma, nombre) VALUES
  (1, 'es', 'Pasteles'),
  (1, 'en', 'Cakes'),
  (2, 'es', 'Galletas'),
  (2, 'en', 'Cookies'),
  (3, 'es', 'Postres'),
  (3, 'en', 'Desserts');

INSERT INTO producto (id_producto, id_categoria, precio, imagen, destacado, activo) VALUES
  (1, 1, 12500, 'img/tres-leches.jpg', 1, 1),
  (2, 1, 14000, 'img/cheesecake.jpg', 1, 1),
  (3, 2, 7500, 'img/galletas.jpg', 1, 1),
  (4, 3, 6000, 'img/cupcakes.jpg', 0, 1),
  (5, 3, 5500, 'img/brownies.jpg', 0, 1),
  (6, 3, 9000, 'img/tarta-limon.jpg', 0, 1);

INSERT INTO producto_traduccion (id_producto, codigo_idioma, nombre, descripcion) VALUES
  (1, 'es', 'Pastel de tres leches', 'Pastel pequeño (8 porciones). Suave, húmedo y con crema ligera.'),
  (1, 'en', 'Three-milk cake', 'Small cake (8 servings). Soft, moist and topped with light cream.'),
  (2, 'es', 'Cheesecake de frutos rojos', 'Mediano (10 porciones). Base crocante y salsa de frutos rojos.'),
  (2, 'en', 'Mixed-berry cheesecake', 'Medium (10 servings). Crunchy base and mixed-berry sauce.'),
  (3, 'es', 'Galletas decoradas', 'Docena personalizada para cada ocasión.'),
  (3, 'en', 'Decorated cookies', 'Personalized dozen for every occasion.'),
  (4, 'es', 'Cupcakes', 'Caja de 6 unidades.'),
  (4, 'en', 'Cupcakes', 'Box of 6.'),
  (5, 'es', 'Brownies', 'Caja de 6 unidades.'),
  (5, 'en', 'Brownies', 'Box of 6.'),
  (6, 'es', 'Tarta de limón', 'Mediana (8 porciones).'),
  (6, 'en', 'Lemon tart', 'Medium (8 servings).');

INSERT INTO traduccion (codigo_idioma, clave, texto) VALUES
  ('es', 'nav_inicio', 'Inicio'),
  ('en', 'nav_inicio', 'Home'),
  ('es', 'nav_productos', 'Productos'),
  ('en', 'nav_productos', 'Products'),
  ('es', 'nav_login', 'Iniciar sesión'),
  ('en', 'nav_login', 'Log in'),
  ('es', 'nav_registro', 'Registrarse'),
  ('en', 'nav_registro', 'Sign up'),
  ('es', 'nav_logout', 'Cerrar sesión'),
  ('en', 'nav_logout', 'Log out'),
  ('es', 'nav_pedidos', 'Mis pedidos'),
  ('en', 'nav_pedidos', 'My orders'),
  ('es', 'nav_admin', 'Administración'),
  ('en', 'nav_admin', 'Administration'),
  ('es', 'nav_hola', 'Hola'),
  ('en', 'nav_hola', 'Hello'),
  ('es', 'nav_idioma', 'Idioma'),
  ('en', 'nav_idioma', 'Language'),
  ('es', 'inicio_etiqueta', 'REPOSTERÍA ARTESANAL'),
  ('en', 'inicio_etiqueta', 'ARTISAN BAKERY'),
  ('es', 'inicio_titulo', 'Dulces momentos, hechos a mano'),
  ('en', 'inicio_titulo', 'Sweet moments, handmade'),
  ('es', 'inicio_texto', 'Pasteles, galletas y postres para tus celebraciones, preparados con ingredientes frescos y mucho cariño.'),
  ('en', 'inicio_texto', 'Cakes, cookies and desserts for your celebrations, made with fresh ingredients and lots of love.'),
  ('es', 'btn_ver_productos', 'Ver productos'),
  ('en', 'btn_ver_productos', 'See products'),
  ('es', 'btn_hacer_pedido', 'Hacer un pedido'),
  ('en', 'btn_hacer_pedido', 'Place an order'),
  ('es', 'inicio_favoritos', 'Nuestros favoritos'),
  ('en', 'inicio_favoritos', 'Our favorites'),
  ('es', 'inicio_cta_titulo', '¿Tienes una celebración cerca?'),
  ('en', 'inicio_cta_titulo', 'Have a celebration coming up?'),
  ('es', 'productos_titulo', 'Productos'),
  ('en', 'productos_titulo', 'Products'),
  ('es', 'filtro_todos', 'Todos'),
  ('en', 'filtro_todos', 'All'),
  ('es', 'btn_agregar', 'Agregar'),
  ('en', 'btn_agregar', 'Add'),
  ('es', 'carrito_titulo', 'Tu pedido'),
  ('en', 'carrito_titulo', 'Your order'),
  ('es', 'carrito_vacio', 'Aún no has agregado productos.'),
  ('en', 'carrito_vacio', 'You have not added any products yet.'),
  ('es', 'carrito_total', 'Total'),
  ('en', 'carrito_total', 'Total'),
  ('es', 'carrito_notas', 'Notas para el pedido (opcional)'),
  ('en', 'carrito_notas', 'Order notes (optional)'),
  ('es', 'btn_confirmar', 'Confirmar pedido'),
  ('en', 'btn_confirmar', 'Confirm order'),
  ('es', 'btn_cerrar', 'Cerrar'),
  ('en', 'btn_cerrar', 'Close'),
  ('es', 'btn_quitar', 'Quitar'),
  ('en', 'btn_quitar', 'Remove'),
  ('es', 'pedido_ok', '¡Pedido registrado! Número de pedido:'),
  ('en', 'pedido_ok', 'Order placed! Order number:'),
  ('es', 'pedido_login', 'Inicia sesión como cliente para confirmar tu pedido.'),
  ('en', 'pedido_login', 'Log in as a customer to confirm your order.'),
  ('es', 'pedido_admin', 'Las cuentas de administrador no realizan pedidos.'),
  ('en', 'pedido_admin', 'Administrator accounts cannot place orders.'),
  ('es', 'prod_unidades', 'unid.'),
  ('en', 'prod_unidades', 'pcs.'),
  ('es', 'lbl_nombre', 'Nombre'),
  ('en', 'lbl_nombre', 'Name'),
  ('es', 'lbl_correo', 'Correo electrónico'),
  ('en', 'lbl_correo', 'Email'),
  ('es', 'lbl_telefono', 'Teléfono'),
  ('en', 'lbl_telefono', 'Phone'),
  ('es', 'info_titulo', 'Información'),
  ('en', 'info_titulo', 'Information'),
  ('es', 'info_horario', 'Horario'),
  ('en', 'info_horario', 'Hours'),
  ('es', 'info_horario_valor', 'Lunes a sábado, 9:00 a. m. – 5:00 p. m.'),
  ('en', 'info_horario_valor', 'Monday to Saturday, 9:00 a.m. – 5:00 p.m.'),
  ('es', 'info_direccion', 'Dirección'),
  ('en', 'info_direccion', 'Address'),
  ('es', 'info_direccion_valor', 'Heredia, Costa Rica'),
  ('en', 'info_direccion_valor', 'Heredia, Costa Rica'),
  ('es', 'pie_nombre', 'Dulce Rincón · Repostería artesanal'),
  ('en', 'pie_nombre', 'Dulce Rincón · Artisan bakery'),
  ('es', 'pie_aviso', 'Prototipo académico – datos ficticios'),
  ('en', 'pie_aviso', 'Academic prototype – fictitious data'),
  ('es', 'login_titulo', 'Iniciar sesión'),
  ('en', 'login_titulo', 'Log in'),
  ('es', 'registro_titulo', 'Crear cuenta'),
  ('en', 'registro_titulo', 'Create account'),
  ('es', 'lbl_password', 'Contraseña'),
  ('en', 'lbl_password', 'Password'),
  ('es', 'lbl_password2', 'Confirmar contraseña'),
  ('en', 'lbl_password2', 'Confirm password'),
  ('es', 'btn_login', 'Entrar'),
  ('en', 'btn_login', 'Sign in'),
  ('es', 'btn_registro', 'Registrarme'),
  ('en', 'btn_registro', 'Sign up'),
  ('es', 'login_sin_cuenta', '¿No tienes cuenta?'),
  ('en', 'login_sin_cuenta', 'Don''t have an account?'),
  ('es', 'registro_con_cuenta', '¿Ya tienes cuenta?'),
  ('en', 'registro_con_cuenta', 'Already have an account?'),
  ('es', 'err_credenciales', 'Correo o contraseña incorrectos.'),
  ('en', 'err_credenciales', 'Incorrect email or password.'),
  ('es', 'err_campos', 'Completa los campos obligatorios.'),
  ('en', 'err_campos', 'Please fill in the required fields.'),
  ('es', 'err_correo_existe', 'Ese correo ya está registrado.'),
  ('en', 'err_correo_existe', 'That email is already registered.'),
  ('es', 'err_password', 'La contraseña debe tener al menos 8 caracteres y coincidir.'),
  ('en', 'err_password', 'The password must have at least 8 characters and match.'),
  ('es', 'err_correo', 'El correo no es válido.'),
  ('en', 'err_correo', 'The email is not valid.'),
  ('es', 'err_generico', 'Ocurrió un error. Inténtalo de nuevo.'),
  ('en', 'err_generico', 'Something went wrong. Please try again.'),
  ('es', 'err_permiso', 'No tienes permiso para ver esta sección.'),
  ('en', 'err_permiso', 'You do not have permission to view this section.'),
  ('es', 'registro_ok', 'Cuenta creada. Ya puedes iniciar sesión.'),
  ('en', 'registro_ok', 'Account created. You can now log in.'),
  ('es', 'pedidos_titulo', 'Mis pedidos'),
  ('en', 'pedidos_titulo', 'My orders'),
  ('es', 'pedidos_vacio', 'Todavía no has hecho pedidos.'),
  ('en', 'pedidos_vacio', 'You have not placed any orders yet.'),
  ('es', 'col_numero', 'N.º'),
  ('en', 'col_numero', 'No.'),
  ('es', 'col_fecha', 'Fecha'),
  ('en', 'col_fecha', 'Date'),
  ('es', 'col_estado', 'Estado'),
  ('en', 'col_estado', 'Status'),
  ('es', 'col_total', 'Total'),
  ('en', 'col_total', 'Total'),
  ('es', 'col_detalle', 'Detalle'),
  ('en', 'col_detalle', 'Details'),
  ('es', 'estado_pendiente', 'Pendiente'),
  ('en', 'estado_pendiente', 'Pending'),
  ('es', 'estado_confirmado', 'Confirmado'),
  ('en', 'estado_confirmado', 'Confirmed'),
  ('es', 'estado_entregado', 'Entregado'),
  ('en', 'estado_entregado', 'Delivered'),
  ('es', 'estado_cancelado', 'Cancelado'),
  ('en', 'estado_cancelado', 'Cancelled'),
  ('es', 'admin_titulo', 'Panel de administración'),
  ('en', 'admin_titulo', 'Administration panel'),
  ('es', 'admin_tab_productos', 'Productos'),
  ('en', 'admin_tab_productos', 'Products'),
  ('es', 'admin_tab_pedidos', 'Pedidos'),
  ('en', 'admin_tab_pedidos', 'Orders'),
  ('es', 'admin_nuevo', 'Nuevo producto'),
  ('en', 'admin_nuevo', 'New product'),
  ('es', 'admin_editar', 'Editar producto'),
  ('en', 'admin_editar', 'Edit product'),
  ('es', 'admin_nombre_es', 'Nombre (español)'),
  ('en', 'admin_nombre_es', 'Name (Spanish)'),
  ('es', 'admin_nombre_en', 'Nombre (inglés)'),
  ('en', 'admin_nombre_en', 'Name (English)'),
  ('es', 'admin_desc_es', 'Descripción (español)'),
  ('en', 'admin_desc_es', 'Description (Spanish)'),
  ('es', 'admin_desc_en', 'Descripción (inglés)'),
  ('en', 'admin_desc_en', 'Description (English)'),
  ('es', 'admin_categoria', 'Categoría'),
  ('en', 'admin_categoria', 'Category'),
  ('es', 'admin_precio', 'Precio (₡)'),
  ('en', 'admin_precio', 'Price (₡)'),
  ('es', 'admin_imagen', 'Imagen (ruta)'),
  ('en', 'admin_imagen', 'Image (path)'),
  ('es', 'admin_destacado', 'Destacado en inicio'),
  ('en', 'admin_destacado', 'Featured on home'),
  ('es', 'admin_activo', 'Activo'),
  ('en', 'admin_activo', 'Active'),
  ('es', 'admin_guardar', 'Guardar'),
  ('en', 'admin_guardar', 'Save'),
  ('es', 'admin_editar_btn', 'Editar'),
  ('en', 'admin_editar_btn', 'Edit'),
  ('es', 'admin_cliente', 'Cliente'),
  ('en', 'admin_cliente', 'Customer'),
  ('es', 'admin_sin_datos', 'No hay registros.'),
  ('en', 'admin_sin_datos', 'No records.'),
  ('es', 'admin_guardado', 'Cambios guardados.'),
  ('en', 'admin_guardado', 'Changes saved.'),
  ('es', 'btn_escribenos', 'Escríbenos'),
  ('en', 'btn_escribenos', 'Write to us'),
  ('es', 'nav_acerca', 'Acerca de'),
  ('en', 'nav_acerca', 'About'),
  ('es', 'nav_contacto', 'Contacto'),
  ('en', 'nav_contacto', 'Contact'),
  ('es', 'acerca_titulo', 'Acerca de nosotros'),
  ('en', 'acerca_titulo', 'About us'),
  ('es', 'acerca_p1', 'Dulce Rincón nació en una cocina familiar de Heredia con una idea simple: hacer postres caseros con ingredientes de calidad.'),
  ('en', 'acerca_p1', 'Dulce Rincón was born in a family kitchen in Heredia with a simple idea: to make homemade desserts with quality ingredients.'),
  ('es', 'acerca_p2', 'Hoy elaboramos pasteles, galletas y postres por encargo para cumpleaños, reuniones y eventos pequeños, siempre con recetas propias.'),
  ('en', 'acerca_p2', 'Today we make cakes, cookies and desserts to order for birthdays, gatherings and small events, always with our own recipes.'),
  ('es', 'acerca_distingue', 'Lo que nos distingue'),
  ('en', 'acerca_distingue', 'What sets us apart'),
  ('es', 'acerca_d1_t', 'Ingredientes frescos'),
  ('en', 'acerca_d1_t', 'Fresh ingredients'),
  ('es', 'acerca_d1_p', 'Usamos productos de calidad y de proveedores locales.'),
  ('en', 'acerca_d1_p', 'We use quality products from local suppliers.'),
  ('es', 'acerca_d2_t', 'Hecho a mano'),
  ('en', 'acerca_d2_t', 'Handmade'),
  ('es', 'acerca_d2_p', 'Cada postre se prepara de manera artesanal.'),
  ('en', 'acerca_d2_p', 'Every dessert is made in an artisan way.'),
  ('es', 'acerca_d3_t', 'Atención cercana'),
  ('en', 'acerca_d3_t', 'Personal attention'),
  ('es', 'acerca_d3_p', 'Te ayudamos a elegir el postre ideal.'),
  ('en', 'acerca_d3_p', 'We help you choose the perfect dessert.'),
  ('es', 'contacto_titulo', 'Contacto'),
  ('en', 'contacto_titulo', 'Contact'),
  ('es', 'lbl_mensaje', 'Mensaje'),
  ('en', 'lbl_mensaje', 'Message'),
  ('es', 'ph_nombre', 'Tu nombre'),
  ('en', 'ph_nombre', 'Your name'),
  ('es', 'ph_correo', 'tucorreo@ejemplo.com'),
  ('en', 'ph_correo', 'youremail@example.com'),
  ('es', 'ph_telefono', '8888 0000'),
  ('en', 'ph_telefono', '8888 0000'),
  ('es', 'ph_mensaje', 'Cuéntanos qué postre necesitas y para qué fecha'),
  ('en', 'ph_mensaje', 'Tell us which dessert you need and for what date'),
  ('es', 'btn_enviar', 'Enviar mensaje'),
  ('en', 'btn_enviar', 'Send message'),
  ('es', 'contacto_ok', '¡Gracias! Recibimos tu mensaje y te contactaremos pronto.'),
  ('en', 'contacto_ok', 'Thank you! We received your message and will contact you soon.');

INSERT INTO configuracion_negocio (clave, valor) VALUES
  ('telefono', '2222-0000'),
  ('correo', 'hola@EjemploCorreo.com');

INSERT INTO pedido (id_pedido, id_usuario, estado, notas) VALUES (1, 2, 'confirmado', 'Cumpleaños, retiro en la tarde');
INSERT INTO detalle_pedido (id_pedido, id_producto, cantidad, precio_unitario) VALUES
  (1, 1, 1, 12500.00),
  (1, 3, 2, 7500.00);
