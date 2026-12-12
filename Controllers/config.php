<?php
// Configuracion de la conexion a MySQL

define('DB_HOST', getenv('DR_DB_HOST') ?: '127.0.0.1');
define('DB_PORT', getenv('DR_DB_PORT') ?: '3306');
define('DB_NAME', getenv('DR_DB_NAME') ?: 'dulce_rincon');
define('DB_USER', getenv('DR_DB_USER') ?: 'root');
define('DB_PASS', getenv('DR_DB_PASS') !== false ? getenv('DR_DB_PASS') : '');
