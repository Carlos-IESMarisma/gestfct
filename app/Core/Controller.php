<?php
namespace App\Core;

// Controlador base: pinta vistas dentro de la plantilla común
abstract class Controller
{
    protected function vista(string $nombre, array $datos = []): void
    {
        extract($datos);
        $contenido = __DIR__ . "/../Views/$nombre.php";
        require __DIR__ . '/../Views/layout/main.php';
    }
}
