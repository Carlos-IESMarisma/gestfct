<?php
namespace App\Core;

// Cabeceras de seguridad y gestión de errores comunes a todas las peticiones
class Seguridad
{
    public static function cabeceras(): void
    {
        header_remove('X-Powered-By');
        header('X-Content-Type-Options: nosniff');
        header('X-Frame-Options: DENY');
        header('Referrer-Policy: strict-origin-when-cross-origin');
        header("Content-Security-Policy: default-src 'self'; style-src 'self' https://cdn.jsdelivr.net; script-src 'self' https://cdn.jsdelivr.net");
    }

    // Ningún error muestra rutas ni trazas al usuario: se registra en el log y se ve una página genérica
    public static function gestionErrores(): void
    {
        ini_set('display_errors', '0');
        ini_set('log_errors', '1');
        set_exception_handler(function (\Throwable $e) {
            error_log($e);
            if (!headers_sent()) {
                http_response_code(500);
            }
            echo "<h1>Se ha producido un error</h1><p>Inténtalo de nuevo más tarde.</p>";
        });
    }
}
