-- =========================================================
-- PROYECTO: SGME - Sistema de Gestion Minimarket Express
-- APRENDIZ: Daniel Felipe Gonzalez Sabogal   FICHA: 3389057
-- MOTOR: PostgreSQL (Supabase)               FECHA: 2026-11-13
-- EVIDENCIAS: GA6-220501096-AA1-EV03, AA2-EV02, AA2-EV03
-- =========================================================
-- El comentario que sigue a cada columna es su descripcion en el
-- diccionario de datos: el diccionario del documento se extrae de este
-- archivo, no se escribe aparte.
-- =========================================================

-- =========================================================
-- 1. LIMPIEZA (orden inverso a la creacion)
-- =========================================================
DROP TABLE IF EXISTS detalle_venta CASCADE;
DROP TABLE IF EXISTS anulacion CASCADE;
DROP TABLE IF EXISTS factura CASCADE;
DROP TABLE IF EXISTS venta CASCADE;
DROP TABLE IF EXISTS lote CASCADE;
DROP TABLE IF EXISTS producto CASCADE;
DROP TABLE IF EXISTS proveedor CASCADE;
DROP TABLE IF EXISTS categoria CASCADE;
DROP TABLE IF EXISTS usuario CASCADE;

-- =========================================================
-- 2. TABLAS INDEPENDIENTES (no tienen llaves foraneas)
-- =========================================================

-- Quien opera el sistema. El proyecto define dos roles y solo dos:
-- administrador y cajero.
CREATE TABLE usuario (
    id_usuario       INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,         -- Identificador unico del usuario
    documento        VARCHAR(15)   NOT NULL UNIQUE,                        -- Cedula con la que inicia sesion
    nombre           VARCHAR(60)   NOT NULL,                               -- Nombres del usuario
    apellido         VARCHAR(60)   NOT NULL,                               -- Apellidos del usuario
    contrasena_hash  VARCHAR(255)  NOT NULL,                               -- Resumen de la contrasena; nunca el texto plano
    rol              VARCHAR(15)   NOT NULL DEFAULT 'cajero'
                     CHECK (rol IN ('administrador', 'cajero')),           -- Perfil que determina los permisos
    activo           BOOLEAN       NOT NULL DEFAULT true,                  -- Falso inhabilita el ingreso sin borrar el historial
    fecha_registro   TIMESTAMPTZ   NOT NULL DEFAULT now()                  -- Momento en que se creo la cuenta
);

-- Clasificacion del producto. Es tabla propia y no un campo de texto
-- dentro de producto, porque repetir el nombre de la categoria en cada
-- fila rompe la tercera forma normal.
CREATE TABLE categoria (
    id_categoria     INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,         -- Identificador unico de la categoria
    nombre           VARCHAR(40)   NOT NULL UNIQUE,                        -- Nombre de la categoria: lacteos, aseo, granos
    descripcion      VARCHAR(120)                                          -- Detalle opcional de que agrupa
);

-- De quien se compra la mercancia. Hace falta para saber a que proveedor
-- reclamar cuando un lote sale vencido o defectuoso.
CREATE TABLE proveedor (
    id_proveedor     INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,         -- Identificador unico del proveedor
    nit              VARCHAR(20)   NOT NULL UNIQUE,                        -- Numero de identificacion tributaria
    nombre           VARCHAR(80)   NOT NULL,                               -- Razon social del proveedor
    telefono         VARCHAR(15),                                          -- Telefono de contacto
    contacto         VARCHAR(80),                                          -- Persona con la que se trata
    activo           BOOLEAN       NOT NULL DEFAULT true                   -- Falso si ya no se le compra
);

-- =========================================================
-- 3. TABLAS DEPENDIENTES (tienen llaves foraneas)
-- =========================================================

-- Lo que se vende. El precio vive aqui, pero el precio con el que se
-- cerro una venta se copia al detalle: ver detalle_venta.
CREATE TABLE producto (
    id_producto      INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,         -- Identificador unico del producto
    codigo_barras    VARCHAR(20)   NOT NULL UNIQUE,                        -- Codigo que lee el escaner en caja
    nombre           VARCHAR(80)   NOT NULL,                               -- Nombre con el que se muestra en pantalla
    precio_venta     NUMERIC(10,2) NOT NULL CHECK (precio_venta > 0),      -- Precio actual al publico
    stock_minimo     INT           NOT NULL DEFAULT 5
                     CHECK (stock_minimo >= 0),                            -- Cantidad bajo la cual se avisa al administrador
    perecedero       BOOLEAN       NOT NULL DEFAULT false,                 -- Verdadero si caduca y exige control de lote
    activo           BOOLEAN       NOT NULL DEFAULT true,                  -- Falso retira el producto sin borrar sus ventas
    id_categoria     INT           NOT NULL
                     REFERENCES categoria (id_categoria) ON DELETE RESTRICT -- Categoria a la que pertenece
);

-- Cada entrada de mercancia, con su fecha de vencimiento. Esta tabla
-- existe porque el requisito de controlar vencimientos no se puede
-- cumplir guardando una sola fecha dentro de producto: del mismo
-- producto entran lotes distintos que vencen en dias distintos.
CREATE TABLE lote (
    id_lote              INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,     -- Identificador unico del lote
    numero_lote          VARCHAR(30)  NOT NULL,                            -- Numero impreso en el empaque
    fecha_vencimiento    DATE,                                             -- Fecha de caducidad; vacia si no es perecedero
    cantidad_disponible  INT          NOT NULL DEFAULT 0
                         CHECK (cantidad_disponible >= 0),                 -- Unidades que quedan de este lote
    fecha_ingreso        DATE         NOT NULL DEFAULT CURRENT_DATE,       -- Dia en que entro la mercancia
    id_producto          INT          NOT NULL
                         REFERENCES producto (id_producto) ON DELETE RESTRICT,  -- Producto del que es este lote
    id_proveedor         INT          NOT NULL
                         REFERENCES proveedor (id_proveedor) ON DELETE RESTRICT, -- Proveedor que lo suministro
    CONSTRAINT uq_lote_numero UNIQUE (id_producto, numero_lote)
);

-- La cabecera de la venta. No se borra nunca: una venta equivocada se
-- anula, y queda el registro de quien la anulo y por que.
CREATE TABLE venta (
    id_venta         INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,         -- Identificador unico de la venta
    fecha_hora       TIMESTAMPTZ   NOT NULL DEFAULT now(),                 -- Momento en que se cerro la venta
    total            NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK (total >= 0),  -- Suma de los subtotales del detalle
    estado           VARCHAR(10)   NOT NULL DEFAULT 'activa'
                     CHECK (estado IN ('activa', 'anulada')),              -- Situacion de la venta
    id_usuario       INT           NOT NULL
                     REFERENCES usuario (id_usuario) ON DELETE RESTRICT    -- Cajero que la registro
);

-- El comprobante que se entrega al cliente. Relacion 1:1 con venta: el
-- UNIQUE sobre id_venta es lo que impide emitir dos facturas de la misma
-- venta.
CREATE TABLE factura (
    id_factura       INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,         -- Identificador unico de la factura
    numero           VARCHAR(20)   NOT NULL UNIQUE,                        -- Numero consecutivo del comprobante
    fecha_emision    TIMESTAMPTZ   NOT NULL DEFAULT now(),                 -- Momento de emision
    id_venta         INT           NOT NULL UNIQUE
                     REFERENCES venta (id_venta) ON DELETE RESTRICT        -- Venta que respalda; unica por venta
);

-- Por que se anulo una venta. Tambien 1:1: una venta se anula una sola
-- vez.
CREATE TABLE anulacion (
    id_anulacion     INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,         -- Identificador unico de la anulacion
    motivo           VARCHAR(200)  NOT NULL,                               -- Razon por la que se anulo
    fecha_hora       TIMESTAMPTZ   NOT NULL DEFAULT now(),                 -- Momento de la anulacion
    id_venta         INT           NOT NULL UNIQUE
                     REFERENCES venta (id_venta) ON DELETE RESTRICT,       -- Venta anulada; una sola vez
    id_usuario       INT           NOT NULL
                     REFERENCES usuario (id_usuario) ON DELETE RESTRICT    -- Quien autorizo la anulacion
);

-- =========================================================
-- 4. TABLAS INTERMEDIAS (relaciones N:M)
-- =========================================================

-- Resuelve el N:M entre venta y producto: una venta lleva muchos
-- productos y un producto aparece en muchas ventas.
--
-- precio_unitario se copia aqui a proposito. Si no se copiara, el precio
-- de una venta de enero habria que leerlo de producto, y ese precio ya
-- cambio: la venta quedaria reescrita sola.
CREATE TABLE detalle_venta (
    id_venta         INT           NOT NULL
                     REFERENCES venta (id_venta) ON DELETE CASCADE,        -- Venta a la que pertenece la linea
    id_producto      INT           NOT NULL
                     REFERENCES producto (id_producto) ON DELETE RESTRICT, -- Producto vendido en la linea
    cantidad         INT           NOT NULL CHECK (cantidad > 0),          -- Unidades vendidas
    precio_unitario  NUMERIC(10,2) NOT NULL CHECK (precio_unitario > 0),   -- Precio del producto el dia de la venta
    subtotal         NUMERIC(12,2) NOT NULL CHECK (subtotal >= 0),         -- Cantidad por precio unitario
    CONSTRAINT pk_detalle_venta PRIMARY KEY (id_venta, id_producto)
);

-- =========================================================
-- 5. MODIFICACIONES E INDICES
-- =========================================================

-- Un nombre en blanco pasaba el NOT NULL y dejaba el producto sin
-- identificar en pantalla.
ALTER TABLE producto
    ADD CONSTRAINT ck_producto_nombre CHECK (length(trim(nombre)) > 0);

-- Un lote no puede venir fechado para vencer antes de haber entrado.
ALTER TABLE lote
    ADD CONSTRAINT ck_lote_fechas
    CHECK (fecha_vencimiento IS NULL OR fecha_vencimiento >= fecha_ingreso);

-- Indices sobre las columnas por las que mas se busca.
CREATE INDEX idx_producto_categoria   ON producto (id_categoria);
CREATE INDEX idx_lote_producto        ON lote (id_producto);
CREATE INDEX idx_lote_vencimiento     ON lote (fecha_vencimiento);
CREATE INDEX idx_venta_fecha          ON venta (fecha_hora);
CREATE INDEX idx_venta_usuario        ON venta (id_usuario);
CREATE INDEX idx_detalle_producto     ON detalle_venta (id_producto);
