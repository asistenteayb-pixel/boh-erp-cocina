-- ============================================================
-- MIGRATION v20 - Tablas faltantes + Activos F&B
-- ============================================================

-- 1. Missing tables (referenced in proxy.php but never defined)

CREATE TABLE IF NOT EXISTS proveedores (
    id_proveedor INT AUTO_INCREMENT PRIMARY KEY,
    nit VARCHAR(50) NOT NULL UNIQUE,
    nombre VARCHAR(200) NOT NULL,
    contacto VARCHAR(200),
    telefono VARCHAR(50),
    email VARCHAR(200),
    direccion TEXT,
    activo BOOLEAN DEFAULT TRUE,
    creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS solicitudes_compras (
    id_solicitud_compra INT AUTO_INCREMENT PRIMARY KEY,
    radicado VARCHAR(80) NOT NULL UNIQUE,
    id_usuario INT NOT NULL,
    estado VARCHAR(50) DEFAULT 'PENDIENTE',
    observaciones TEXT,
    proveedor VARCHAR(200) DEFAULT NULL,
    fecha_solicitud TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_aprobacion TIMESTAMP NULL,
    fecha_cotizacion TIMESTAMP NULL,
    fecha_compra TIMESTAMP NULL,
    fecha_entrega TIMESTAMP NULL,
    aprobado_por INT DEFAULT NULL,
    cotizado_por INT DEFAULT NULL,
    comprado_por INT DEFAULT NULL,
    entregado_por INT DEFAULT NULL,
    datos_extra TEXT,
    creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario),
    FOREIGN KEY (aprobado_por) REFERENCES usuarios(id_usuario),
    FOREIGN KEY (cotizado_por) REFERENCES usuarios(id_usuario),
    FOREIGN KEY (comprado_por) REFERENCES usuarios(id_usuario),
    FOREIGN KEY (entregado_por) REFERENCES usuarios(id_usuario),
    INDEX idx_sc_estado (estado),
    INDEX idx_sc_radicado (radicado)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS detalle_solicitud_compra (
    id_detalle_compra INT AUTO_INCREMENT PRIMARY KEY,
    id_solicitud_compra INT NOT NULL,
    id_insumo INT NOT NULL,
    cantidad_solicitada DECIMAL(12,2) NOT NULL,
    cantidad_cotizada DECIMAL(12,2),
    cantidad_comprada DECIMAL(12,2),
    costo_unitario DECIMAL(12,2) DEFAULT 0,
    FOREIGN KEY (id_solicitud_compra) REFERENCES solicitudes_compras(id_solicitud_compra) ON DELETE CASCADE,
    FOREIGN KEY (id_insumo) REFERENCES insumos(id_insumo),
    INDEX idx_dsc_solicitud (id_solicitud_compra)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS compras_ordenes (
    id_orden INT AUTO_INCREMENT PRIMARY KEY,
    numero_orden VARCHAR(80) NOT NULL UNIQUE,
    id_proveedor INT NOT NULL,
    id_usuario INT NOT NULL,
    estado VARCHAR(50) DEFAULT 'PENDIENTE',
    total DECIMAL(14,2) DEFAULT 0,
    fecha_orden TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_entrega_esperada DATE,
    observaciones TEXT,
    creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_proveedor) REFERENCES proveedores(id_proveedor),
    FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS compras_detalle (
    id_detalle INT AUTO_INCREMENT PRIMARY KEY,
    id_orden INT NOT NULL,
    id_insumo INT NOT NULL,
    cantidad DECIMAL(12,2) NOT NULL,
    costo_unitario DECIMAL(12,2) DEFAULT 0,
    subtotal DECIMAL(14,2) DEFAULT 0,
    FOREIGN KEY (id_orden) REFERENCES compras_ordenes(id_orden) ON DELETE CASCADE,
    FOREIGN KEY (id_insumo) REFERENCES insumos(id_insumo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS compras_entradas (
    id_entrada INT AUTO_INCREMENT PRIMARY KEY,
    id_orden INT NOT NULL,
    numero_entrada VARCHAR(80) NOT NULL UNIQUE,
    id_usuario INT NOT NULL,
    fecha_entrada TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    observaciones TEXT,
    FOREIGN KEY (id_orden) REFERENCES compras_ordenes(id_orden),
    FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS kardex_movimientos (
    id_kardex INT AUTO_INCREMENT PRIMARY KEY,
    id_insumo INT NOT NULL,
    tipo_movimiento VARCHAR(50) NOT NULL,
    cantidad DECIMAL(12,2) NOT NULL,
    stock_resultante DECIMAL(12,2) NOT NULL,
    referencia VARCHAR(200),
    id_usuario INT,
    fecha_movimiento TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    detalles TEXT,
    FOREIGN KEY (id_insumo) REFERENCES insumos(id_insumo),
    FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario),
    INDEX idx_kardex_insumo (id_insumo),
    INDEX idx_kardex_fecha (fecha_movimiento)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS caja_menor_movimientos (
    id_movimiento INT AUTO_INCREMENT PRIMARY KEY,
    tipo VARCHAR(20) NOT NULL,
    descripcion TEXT NOT NULL,
    monto DECIMAL(14,2) NOT NULL,
    id_usuario INT NOT NULL,
    fecha TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    comprobante TEXT,
    FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS fayb06_recibidos (
    id_recibido INT AUTO_INCREMENT PRIMARY KEY,
    id_form INT,
    producto VARCHAR(200) NOT NULL,
    proveedor VARCHAR(200),
    cantidad_recibida DECIMAL(12,2) NOT NULL,
    unidad VARCHAR(40),
    lote VARCHAR(100),
    fecha_vencimiento DATE,
    temperatura DECIMAL(5,2),
    calidad_ok BOOLEAN DEFAULT TRUE,
    observaciones TEXT,
    id_usuario INT NOT NULL,
    fecha TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 2. ACTIVOS F&B (Food & Beverage Assets / Mantenimiento)
-- ============================================================

CREATE TABLE IF NOT EXISTS activos_fb (
    id_activo INT AUTO_INCREMENT PRIMARY KEY,
    codigo_interno VARCHAR(80) NOT NULL UNIQUE,
    nombre VARCHAR(200) NOT NULL,
    marca VARCHAR(150),
    modelo VARCHAR(150),
    numero_serie VARCHAR(150),
    ubicacion VARCHAR(200),
    estacion_id INT,
    fecha_activacion DATE,
    estado VARCHAR(50) DEFAULT 'OPERATIVO',
    foto_url TEXT,
    descripcion TEXT,
    activo BOOLEAN DEFAULT TRUE,
    creado_por INT,
    creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    actualizado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (estacion_id) REFERENCES estaciones(id_estacion) ON DELETE SET NULL,
    FOREIGN KEY (creado_por) REFERENCES usuarios(id_usuario),
    INDEX idx_activos_estado (estado),
    INDEX idx_activos_ubicacion (ubicacion)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS activos_intervenciones (
    id_intervencion INT AUTO_INCREMENT PRIMARY KEY,
    id_activo INT NOT NULL,
    tipo_intervencion VARCHAR(100) NOT NULL,
    descripcion TEXT NOT NULL,
    fecha_intervencion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    responsable VARCHAR(200),
    estado_equipo VARCHAR(50) DEFAULT 'OPERATIVO',
    costo DECIMAL(12,2) DEFAULT 0,
    observaciones TEXT,
    FOREIGN KEY (id_activo) REFERENCES activos_fb(id_activo) ON DELETE CASCADE,
    INDEX idx_intervenciones_activo (id_activo),
    INDEX idx_intervenciones_fecha (fecha_intervencion)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 3. Cierre contable y bloqueo
-- ============================================================

CREATE TABLE IF NOT EXISTS cierres_mensuales (
    id_cierre INT AUTO_INCREMENT PRIMARY KEY,
    mes_anio VARCHAR(7) NOT NULL UNIQUE,
    fecha_cierre DATE NOT NULL,
    id_usuario INT NOT NULL,
    creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS ventas_cotizaciones (
    id_cotizacion INT AUTO_INCREMENT PRIMARY KEY,
    cliente VARCHAR(200) NOT NULL,
    evento VARCHAR(200),
    pax INT DEFAULT 0,
    fecha_evento DATE,
    total DECIMAL(14,2) DEFAULT 0,
    id_usuario INT NOT NULL,
    estado VARCHAR(50) DEFAULT 'COTIZADO',
    creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS ventas_detalle (
    id_detalle INT AUTO_INCREMENT PRIMARY KEY,
    id_cotizacion INT NOT NULL,
    descripcion VARCHAR(300) NOT NULL,
    cantidad INT DEFAULT 1,
    precio_unitario DECIMAL(12,2) DEFAULT 0,
    subtotal DECIMAL(14,2) DEFAULT 0,
    FOREIGN KEY (id_cotizacion) REFERENCES ventas_cotizaciones(id_cotizacion) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS ventas_perdidas (
    id_perdida INT AUTO_INCREMENT PRIMARY KEY,
    id_insumo INT NOT NULL,
    cantidad DECIMAL(12,2) NOT NULL,
    fecha DATE NOT NULL,
    motivo TEXT,
    id_usuario INT,
    creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_insumo) REFERENCES insumos(id_insumo),
    FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Add column for foto in activos if not exists
ALTER TABLE activos_fb ADD COLUMN IF NOT EXISTS foto_data LONGTEXT AFTER foto_url;
