-- =============================================
-- Script de creación de Base de Datos: Empresa
-- Sistema de Gestión Empresarial
-- Motor: MySQL
-- =============================================

-- Crear base de datos
DROP DATABASE IF EXISTS empresa;
CREATE DATABASE empresa
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;

USE empresa;

-- =============================================
-- Tabla: role
-- Descripción: Almacena los roles de usuario
-- =============================================
CREATE TABLE role (
    id INT AUTO_INCREMENT,
    nombre VARCHAR(20) NOT NULL,
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- Tabla: usuario
-- Descripción: Almacena información de usuarios
-- =============================================
CREATE TABLE usuario (
    id INT AUTO_INCREMENT,
    nombre VARCHAR(100) NOT NULL,
    password VARCHAR(1000) NOT NULL,
    fecha_inicio DATETIME NOT NULL,
    fecha_fin DATETIME NULL,
    role_id INT NOT NULL,
    PRIMARY KEY (id),
    CONSTRAINT fk_usuario_role FOREIGN KEY (role_id) 
        REFERENCES role(id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    INDEX idx_usuario_nombre (nombre),
    INDEX idx_usuario_role_id (role_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- Tabla: producto
-- Descripción: Catálogo de productos
-- =============================================
CREATE TABLE producto (
    id INT AUTO_INCREMENT,
    nombre VARCHAR(200) NOT NULL,
    detalle VARCHAR(1000) NOT NULL DEFAULT '',
    url VARCHAR(2000) NOT NULL DEFAULT '',
    precio_actual DOUBLE NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    INDEX idx_producto_nombre (nombre),
    INDEX idx_producto_precio (precio_actual)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- Tabla: almacen
-- Descripción: Almacenes y tiendas
-- =============================================
CREATE TABLE almacen (
    id INT AUTO_INCREMENT,
    nombre VARCHAR(200) NOT NULL,
    direccion VARCHAR(500) NOT NULL DEFAULT '',
    direccion_maps VARCHAR(2000) NOT NULL DEFAULT '',
    es_tienda TINYINT(1) NOT NULL DEFAULT 0,
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- Tabla: existencias
-- Descripción: Control de inventario por almacén
-- =============================================
CREATE TABLE existencias (
    id_producto INT NOT NULL,
    id_almacen INT NOT NULL,
    stock DECIMAL(10,2) NOT NULL DEFAULT 0,
    stock_alerta DECIMAL(10,2) NOT NULL DEFAULT 1,
    PRIMARY KEY (id_producto, id_almacen),
    CONSTRAINT fk_existencias_producto FOREIGN KEY (id_producto) 
        REFERENCES producto(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_existencias_almacen FOREIGN KEY (id_almacen) 
        REFERENCES almacen(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- Tabla: carrito
-- Descripción: Carrito de compras por usuario
-- =============================================
CREATE TABLE carrito (
    id_usuario INT NOT NULL,
    id_producto INT NOT NULL,
    cantidad INT NOT NULL,
    PRIMARY KEY (id_usuario, id_producto),
    CONSTRAINT fk_carrito_usuario FOREIGN KEY (id_usuario) 
        REFERENCES usuario(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_carrito_producto FOREIGN KEY (id_producto) 
        REFERENCES producto(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- Tabla: tipo_actualizacion
-- Descripción: Tipos de movimientos (compra, venta, etc.)
-- =============================================
CREATE TABLE tipo_actualizacion (
    id INT AUTO_INCREMENT,
    detalle VARCHAR(30) NOT NULL,
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- Tabla: actualizacion
-- Descripción: Registro de movimientos de inventario
-- =============================================
CREATE TABLE actualizacion (
    id INT AUTO_INCREMENT,
    id_tienda INT NOT NULL,
    numero_recibo VARCHAR(200) NOT NULL,
    fecha DATETIME NOT NULL,
    id_usuario INT NOT NULL,
    precio_total DOUBLE NOT NULL,
    precio_final DOUBLE NOT NULL,
    descuento_total DOUBLE NOT NULL,
    tipo_actualizacion INT NOT NULL,
    PRIMARY KEY (id),
    CONSTRAINT fk_actualizacion_almacen FOREIGN KEY (id_tienda) 
        REFERENCES almacen(id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT fk_actualizacion_usuario FOREIGN KEY (id_usuario) 
        REFERENCES usuario(id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT fk_actualizacion_tipo FOREIGN KEY (tipo_actualizacion) 
        REFERENCES tipo_actualizacion(id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    INDEX idx_actualizacion_fecha (fecha),
    INDEX idx_actualizacion_numero_recibo (numero_recibo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- Tabla: producto_actualizacion
-- Descripción: Detalle de productos en cada movimiento
-- =============================================
CREATE TABLE producto_actualizacion (
    id_actualizacion INT NOT NULL,
    id_producto INT NOT NULL,
    cantidad INT NOT NULL,
    precio_unitario DOUBLE NOT NULL,
    descuento DOUBLE NOT NULL DEFAULT 0,
    precio_final DOUBLE NOT NULL,
    PRIMARY KEY (id_actualizacion, id_producto),
    CONSTRAINT fk_producto_act_actualizacion FOREIGN KEY (id_actualizacion) 
        REFERENCES actualizacion(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_producto_act_producto FOREIGN KEY (id_producto) 
        REFERENCES producto(id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- Tabla: transferencia
-- Descripción: Transferencias entre almacenes
-- =============================================
CREATE TABLE transferencia (
    id INT AUTO_INCREMENT,
    id_ingreso INT NOT NULL,
    id_egreso INT NOT NULL,
    PRIMARY KEY (id),
    CONSTRAINT fk_transferencia_ingreso FOREIGN KEY (id_ingreso) 
        REFERENCES actualizacion(id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT fk_transferencia_egreso FOREIGN KEY (id_egreso) 
        REFERENCES actualizacion(id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- Datos iniciales (opcional)
-- =============================================

-- Insertar roles básicos
INSERT INTO tipo_actualizacion (detalle) VALUES 
('COMPRA'),
('VENTA'),
('AJUSTE_INVENTARIO'),
('TRANSFERENCIA_SALIDA'),
('TRANSFERENCIA_ENTRADA'),
('DEVOLUCION');

-- =============================================
-- Fin del script
-- =============================================