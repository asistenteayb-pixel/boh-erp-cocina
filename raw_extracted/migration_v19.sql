-- ============================================================
-- BOH Operativo V19 - Migration: Database Restructuring
-- Adds: grupos_insumos, foreign keys, schema improvements
-- ============================================================

START TRANSACTION;

-- 1. Create grupos_insumos lookup table
CREATE TABLE IF NOT EXISTS grupos_insumos (
    id_grupo INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(120) NOT NULL UNIQUE,
    descripcion TEXT,
    activo BOOLEAN DEFAULT TRUE,
    creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 2. Seed grupos from Excel catalog
INSERT INTO grupos_insumos (id_grupo, nombre) VALUES
    (1, 'CARNES ROJAS'),
    (2, 'CARNES BLANCAS'),
    (3, 'CARNES FRIAS'),
    (4, 'MARISCOS'),
    (5, 'FRUTAS'),
    (6, 'LACTEOS'),
    (7, 'TUBERCULOS'),
    (8, 'ENLATADOS'),
    (9, 'ENCURTIDOS'),
    (10, 'PANES')
ON DUPLICATE KEY UPDATE nombre=VALUES(nombre);

-- 3. Add id_grupo FK to insumos (nullable to avoid breaking existing rows)
ALTER TABLE insumos
    ADD COLUMN IF NOT EXISTS id_grupo INT DEFAULT NULL AFTER categoria,
    ADD INDEX IF NOT EXISTS idx_insumos_grupo (id_grupo);

-- Only add FK if it doesn't exist
SET @fk_exists = 0;
SELECT COUNT(*) INTO @fk_exists FROM information_schema.TABLE_CONSTRAINTS
    WHERE CONSTRAINT_SCHEMA = DATABASE() AND TABLE_NAME = 'insumos'
    AND CONSTRAINT_NAME = 'fk_insumo_grupo';
IF @fk_exists = 0 THEN
    ALTER TABLE insumos
        ADD CONSTRAINT fk_insumo_grupo
        FOREIGN KEY (id_grupo) REFERENCES grupos_insumos(id_grupo)
        ON DELETE SET NULL ON UPDATE CASCADE;
END IF;

-- 4. Add timestamps and user tracking to solicitudes_compras
ALTER TABLE solicitudes_compras
    ADD COLUMN IF NOT EXISTS fecha_aprobacion TIMESTAMP NULL AFTER fecha_solicitud,
    ADD COLUMN IF NOT EXISTS fecha_cotizacion TIMESTAMP NULL AFTER fecha_aprobacion,
    ADD COLUMN IF NOT EXISTS fecha_compra TIMESTAMP NULL AFTER fecha_cotizacion,
    ADD COLUMN IF NOT EXISTS fecha_entrega TIMESTAMP NULL AFTER fecha_compra,
    ADD COLUMN IF NOT EXISTS aprobado_por INT DEFAULT NULL AFTER fecha_entrega,
    ADD COLUMN IF NOT EXISTS cotizado_por INT DEFAULT NULL AFTER aprobado_por,
    ADD COLUMN IF NOT EXISTS comprado_por INT DEFAULT NULL AFTER cotizado_por,
    ADD COLUMN IF NOT EXISTS entregado_por INT DEFAULT NULL AFTER comprado_por,
    ADD COLUMN IF NOT EXISTS proveedor VARCHAR(200) DEFAULT NULL AFTER entregado_por,
    ADD COLUMN IF NOT EXISTS observaciones TEXT DEFAULT NULL AFTER proveedor,
    ADD INDEX IF NOT EXISTS idx_sc_estado (estado);

-- 5. Add FK for user tracking in solicitudes_compras (safe add)
SET @fk_sc_aprob = 0;
SELECT COUNT(*) INTO @fk_sc_aprob FROM information_schema.TABLE_CONSTRAINTS
    WHERE CONSTRAINT_SCHEMA = DATABASE() AND TABLE_NAME = 'solicitudes_compras'
    AND CONSTRAINT_NAME = 'fk_sc_aprobado';
IF @fk_sc_aprob = 0 THEN
    ALTER TABLE solicitudes_compras
        ADD CONSTRAINT fk_sc_aprobado FOREIGN KEY (aprobado_por) REFERENCES usuarios(id_usuario) ON DELETE SET NULL,
        ADD CONSTRAINT fk_sc_cotizado FOREIGN KEY (cotizado_por) REFERENCES usuarios(id_usuario) ON DELETE SET NULL,
        ADD CONSTRAINT fk_sc_comprado FOREIGN KEY (comprado_por) REFERENCES usuarios(id_usuario) ON DELETE SET NULL,
        ADD CONSTRAINT fk_sc_entregado FOREIGN KEY (entregado_por) REFERENCES usuarios(id_usuario) ON DELETE SET NULL;
END IF;

-- 6. Create estaciones (bodegas/areas) table for multi-station support
CREATE TABLE IF NOT EXISTS estaciones (
    id_estacion INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL UNIQUE,
    tipo ENUM('cocina', 'bar', 'buffet', 'pasteleria', 'otro') DEFAULT 'cocina',
    activo BOOLEAN DEFAULT TRUE,
    creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO estaciones (nombre, tipo) VALUES
    ('COCINA PRINCIPAL', 'cocina'),
    ('COCINA FRIA', 'cocina'),
    ('COCINA LE PLACE', 'cocina'),
    ('PANADERIA', 'pasteleria'),
    ('PASTELERIA', 'pasteleria'),
    ('BAR', 'bar'),
    ('BUFFET', 'buffet')
ON DUPLICATE KEY UPDATE nombre=VALUES(nombre);

-- 7. Seed bodegas_estaciones in configuraciones for frontend dropdown
INSERT INTO configuraciones (clave, valor) VALUES (
    'bodegas_estaciones',
    '["COCINA PRINCIPAL","COCINA FRIA","COCINA LE PLACE","PANADERIA","PASTELERIA","BAR","BUFFET"]'
) ON DUPLICATE KEY UPDATE valor=VALUES(valor);

-- 8. Add estacion FK to solicitudes
ALTER TABLE solicitudes
    ADD COLUMN IF NOT EXISTS id_estacion INT DEFAULT NULL AFTER id_solicitud,
    ADD INDEX IF NOT EXISTS idx_solicitudes_estacion (id_estacion);

SET @fk_sol_est = 0;
SELECT COUNT(*) INTO @fk_sol_est FROM information_schema.TABLE_CONSTRAINTS
    WHERE CONSTRAINT_SCHEMA = DATABASE() AND TABLE_NAME = 'solicitudes'
    AND CONSTRAINT_NAME = 'fk_solicitud_estacion';
IF @fk_sol_est = 0 THEN
    ALTER TABLE solicitudes
        ADD CONSTRAINT fk_solicitud_estacion
        FOREIGN KEY (id_estacion) REFERENCES estaciones(id_estacion)
        ON DELETE SET NULL ON UPDATE CASCADE;
END IF;

-- 8. Add service type (servicio) column to solicitudes if not exists
ALTER TABLE solicitudes
    ADD COLUMN IF NOT EXISTS servicio VARCHAR(60) DEFAULT NULL AFTER id_estacion;

-- 9. Add timestamps for the 3-actor flow on solicitudes
ALTER TABLE solicitudes
    ADD COLUMN IF NOT EXISTS fecha_aprobacion TIMESTAMP NULL AFTER fecha_solicitud,
    ADD COLUMN IF NOT EXISTS fecha_despacho TIMESTAMP NULL AFTER fecha_aprobacion,
    ADD COLUMN IF NOT EXISTS aprobado_por INT DEFAULT NULL AFTER fecha_despacho,
    ADD COLUMN IF NOT EXISTS despachado_por INT DEFAULT NULL AFTER aprobado_por;

COMMIT;
