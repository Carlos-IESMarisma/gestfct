<?php
// Configuración leída de variables de entorno (definidas en docker-compose.yml)
return [
    'db' => [
        'host' => getenv('DB_HOST') ?: 'localhost',
        'name' => getenv('DB_NAME') ?: 'gestfct',
        'user' => getenv('DB_USER') ?: 'gestfct',
        'pass' => getenv('DB_PASS') ?: '',
    ],
];
