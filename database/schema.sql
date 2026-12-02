-- GestFCT - Modelo de base de datos (MySQL 8)
-- Gestión y seguimiento de las prácticas en empresa

CREATE DATABASE IF NOT EXISTS gestfct
  CHARACTER SET utf8mb4 COLLATE utf8mb4_spanish_ci;
USE gestfct;

-- Empresas colaboradoras
CREATE TABLE empresas (
    id               INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    cif              VARCHAR(9)   NOT NULL UNIQUE,
    nombre           VARCHAR(150) NOT NULL,
    sector           VARCHAR(100),
    direccion        VARCHAR(200),
    localidad        VARCHAR(100),
    telefono         VARCHAR(15),
    email_contacto   VARCHAR(150),
    persona_contacto VARCHAR(150),
    activa           BOOLEAN      NOT NULL DEFAULT TRUE
) ENGINE=InnoDB;

-- Todos los usuarios de la aplicación, con su rol.
-- empresa_id solo se rellena para los tutores de empresa.
CREATE TABLE usuarios (
    id            INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    email         VARCHAR(150) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    nombre        VARCHAR(80)  NOT NULL,
    apellidos     VARCHAR(120) NOT NULL,
    rol           ENUM('coordinador','alumno','tutor_docente','tutor_empresa') NOT NULL,
    empresa_id    INT UNSIGNED NULL,
    activo        BOOLEAN      NOT NULL DEFAULT TRUE,
    creado_en     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_usuario_empresa FOREIGN KEY (empresa_id) REFERENCES empresas(id)
) ENGINE=InnoDB;

-- Datos académicos del alumnado (relación 1:1 con usuarios)
CREATE TABLE alumnos (
    usuario_id        INT UNSIGNED PRIMARY KEY,
    dni               VARCHAR(9)  NOT NULL UNIQUE,
    ciclo             VARCHAR(10) NOT NULL,      -- DAW, DAM, ASIR, SMR...
    curso_academico   VARCHAR(9)  NOT NULL,      -- 2026-2027
    horas_requeridas  SMALLINT UNSIGNED NOT NULL DEFAULT 370,
    CONSTRAINT fk_alumno_usuario FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- Plazas que ofrece cada empresa en un curso
CREATE TABLE plazas (
    id              INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    empresa_id      INT UNSIGNED NOT NULL,
    perfil          VARCHAR(100) NOT NULL,       -- Desarrollo web, Sistemas...
    descripcion     TEXT,
    num_plazas      TINYINT UNSIGNED NOT NULL DEFAULT 1,
    curso_academico VARCHAR(9)   NOT NULL,
    CONSTRAINT fk_plaza_empresa FOREIGN KEY (empresa_id) REFERENCES empresas(id)
) ENGINE=InnoDB;

-- Asignación de un alumno a una plaza con sus dos tutores
CREATE TABLE asignaciones (
    id                INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    alumno_id         INT UNSIGNED NOT NULL,
    plaza_id          INT UNSIGNED NOT NULL,
    tutor_docente_id  INT UNSIGNED NOT NULL,
    tutor_empresa_id  INT UNSIGNED NOT NULL,
    fecha_inicio      DATE NOT NULL,
    fecha_fin         DATE NOT NULL,
    estado            ENUM('pendiente','en_curso','finalizada') NOT NULL DEFAULT 'pendiente',
    CONSTRAINT fk_asig_alumno        FOREIGN KEY (alumno_id)        REFERENCES alumnos(usuario_id),
    CONSTRAINT fk_asig_plaza         FOREIGN KEY (plaza_id)         REFERENCES plazas(id),
    CONSTRAINT fk_asig_tutor_docente FOREIGN KEY (tutor_docente_id) REFERENCES usuarios(id),
    CONSTRAINT fk_asig_tutor_empresa FOREIGN KEY (tutor_empresa_id) REFERENCES usuarios(id),
    CONSTRAINT chk_asig_fechas CHECK (fecha_fin >= fecha_inicio)
) ENGINE=InnoDB;

-- Diario de prácticas: un registro por día y asignación
CREATE TABLE registros_horas (
    id            INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    asignacion_id INT UNSIGNED NOT NULL,
    fecha         DATE NOT NULL,
    horas         DECIMAL(4,2) NOT NULL,
    tareas        TEXT NOT NULL,
    estado        ENUM('pendiente','validado','devuelto') NOT NULL DEFAULT 'pendiente',
    comentario    VARCHAR(500),
    validado_por  INT UNSIGNED NULL,
    validado_en   DATETIME NULL,
    CONSTRAINT fk_reg_asignacion FOREIGN KEY (asignacion_id) REFERENCES asignaciones(id) ON DELETE CASCADE,
    CONSTRAINT fk_reg_validador  FOREIGN KEY (validado_por)  REFERENCES usuarios(id),
    CONSTRAINT uq_reg_dia UNIQUE (asignacion_id, fecha),
    CONSTRAINT chk_reg_horas CHECK (horas > 0 AND horas <= 10)
) ENGINE=InnoDB;

-- Valoración final del tutor de empresa (una por asignación)
CREATE TABLE valoraciones (
    id                     INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    asignacion_id          INT UNSIGNED NOT NULL UNIQUE,
    puntualidad            TINYINT UNSIGNED NOT NULL,
    actitud                TINYINT UNSIGNED NOT NULL,
    conocimientos_tecnicos TINYINT UNSIGNED NOT NULL,
    trabajo_en_equipo      TINYINT UNSIGNED NOT NULL,
    iniciativa             TINYINT UNSIGNED NOT NULL,
    observaciones          TEXT,
    fecha                  DATE NOT NULL,
    CONSTRAINT fk_val_asignacion FOREIGN KEY (asignacion_id) REFERENCES asignaciones(id) ON DELETE CASCADE,
    CONSTRAINT chk_val_notas CHECK (
        puntualidad BETWEEN 1 AND 10 AND actitud BETWEEN 1 AND 10 AND
        conocimientos_tecnicos BETWEEN 1 AND 10 AND trabajo_en_equipo BETWEEN 1 AND 10 AND
        iniciativa BETWEEN 1 AND 10)
) ENGINE=InnoDB;

-- Vista con el progreso de horas validadas de cada alumno
CREATE VIEW v_progreso_alumnos AS
SELECT a.id AS asignacion_id,
       u.nombre, u.apellidos,
       e.nombre AS empresa,
       al.horas_requeridas,
       COALESCE(SUM(CASE WHEN r.estado = 'validado' THEN r.horas END), 0) AS horas_validadas,
       ROUND(100 * COALESCE(SUM(CASE WHEN r.estado = 'validado' THEN r.horas END), 0)
             / al.horas_requeridas, 1) AS porcentaje
FROM asignaciones a
JOIN alumnos al   ON al.usuario_id = a.alumno_id
JOIN usuarios u   ON u.id = al.usuario_id
JOIN plazas p     ON p.id = a.plaza_id
JOIN empresas e   ON e.id = p.empresa_id
LEFT JOIN registros_horas r ON r.asignacion_id = a.id
GROUP BY a.id, u.nombre, u.apellidos, e.nombre, al.horas_requeridas;
