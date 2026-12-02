<?php
// Punto de entrada único (front controller)
declare(strict_types=1);

spl_autoload_register(function (string $clase) {
    $prefijo = 'App\\';
    if (str_starts_with($clase, $prefijo)) {
        $ruta = __DIR__ . '/../app/' . str_replace('\\', '/', substr($clase, strlen($prefijo))) . '.php';
        if (is_file($ruta)) require $ruta;
    }
});

use App\Core\Router;
use App\Core\Seguridad;
use App\Controllers\InicioController;

Seguridad::gestionErrores();
Seguridad::cabeceras();

$router = new Router();
$router->get('/', [InicioController::class, 'index']);

$router->despachar($_SERVER['REQUEST_METHOD'], $_SERVER['REQUEST_URI']);
