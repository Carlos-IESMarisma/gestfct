# GestFCT

Aplicación web para gestionar y hacer el seguimiento de las prácticas en empresa del alumnado de FP.
Proyecto Intermodular de 2º DAW – IES La Marisma (curso 2026-2027).

## Funcionalidades previstas

- Cuatro roles: coordinador/a de prácticas, alumno/a, tutor/a docente y tutor/a de empresa.
- Gestión de empresas, plazas y asignación de alumnos.
- Diario de horas con validación por los tutores y panel de progreso.
- Valoración final del tutor de empresa y exportación a PDF.

## Tecnologías

| Capa | Tecnología |
| --- | --- |
| Frontend | HTML5, CSS3, JavaScript, Bootstrap 5 |
| Backend | PHP 8.3 (MVC propio, PDO) |
| Base de datos | MySQL 8 |
| Despliegue | Docker y Docker Compose (Apache + MySQL) |

## Puesta en marcha

```bash
git clone https://github.com/Carlos-IESMarisma/gestfct
cd gestfct
cp .env.example .env      # y cambia las contraseñas
docker compose up -d --build
```

La aplicación queda en http://localhost:8080. La base de datos se crea automáticamente
con `database/schema.sql` la primera vez que arranca el contenedor de MySQL.

## Estructura

```
app/
  Controllers/   controladores
  Core/          Router, Controller base y conexión a la BD
  Models/        modelos (acceso a datos)
  Views/         vistas y plantilla común
config/          configuración (lee variables de entorno)
database/        script SQL del modelo de datos
docs/            documentación y diagrama E/R
public/          raíz web: index.php, CSS y JS
```

## Estado

Sprint 0 / 1ª entrega: análisis, diseño de la base de datos y estructura del proyecto.
