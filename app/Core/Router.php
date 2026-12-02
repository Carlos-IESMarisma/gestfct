<?php
namespace App\Core;

// Enrutador mínimo: asocia "MÉTODO /ruta" con [Controlador, método]
class Router
{
    private array $rutas = [];

    public function get(string $ruta, array $accion): void  { $this->rutas['GET'][$ruta] = $accion; }
    public function post(string $ruta, array $accion): void { $this->rutas['POST'][$ruta] = $accion; }

    public function despachar(string $metodo, string $uri): void
    {
        $ruta = rtrim(parse_url($uri, PHP_URL_PATH), '/') ?: '/';
        $accion = $this->rutas[$metodo][$ruta] ?? null;
        if (!$accion) {
            // La ruta existe con otro método: 405 en lugar de 404
            $permitidos = array_keys(array_filter($this->rutas, fn($r) => isset($r[$ruta])));
            if ($permitidos) {
                http_response_code(405);
                header('Allow: ' . implode(', ', $permitidos));
                echo "Método no permitido";
                return;
            }
            http_response_code(404);
            echo "Página no encontrada";
            return;
        }
        [$clase, $fn] = $accion;
        (new $clase())->$fn();
    }
}
