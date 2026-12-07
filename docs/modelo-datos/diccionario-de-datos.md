# Diccionario de datos · SGME

Las nueve tablas del **Sistema de Gestión Minimarket Express** sobre
PostgreSQL (Supabase). Cada fila corresponde a una columna del script
`esquema.sql` de esta misma carpeta.

- **Tablas:** 9
- **Columnas:** 51
- **Motor:** PostgreSQL 16 sobre Supabase
- **Aprendiz:** Daniel Felipe González Sabogal · Ficha 3389057

---

## usuario

| Columna | Tipo | Llave | Restricciones | Referencia | Descripción |
|---|---|---|---|---|---|
| `id_usuario` | INT | PK | IDENTITY | — | Identificador unico del usuario |
| `documento` | VARCHAR(15) | — | NOT NULL, UNIQUE | — | Cedula con la que inicia sesion |
| `nombre` | VARCHAR(60) | — | NOT NULL | — | Nombres del usuario |
| `apellido` | VARCHAR(60) | — | NOT NULL | — | Apellidos del usuario |
| `contrasena_hash` | VARCHAR(255) | — | NOT NULL | — | Resumen de la contrasena; nunca el texto plano |
| `rol` | VARCHAR(15) | — | NOT NULL, CHECK, DEFAULT 'cajero' | — | Perfil que determina los permisos |
| `activo` | BOOLEAN | — | NOT NULL, DEFAULT true | — | Falso inhabilita el ingreso sin borrar el historial |
| `fecha_registro` | TIMESTAMPTZ | — | NOT NULL, DEFAULT now() | — | Momento en que se creo la cuenta |

## categoria

| Columna | Tipo | Llave | Restricciones | Referencia | Descripción |
|---|---|---|---|---|---|
| `id_categoria` | INT | PK | IDENTITY | — | Identificador unico de la categoria |
| `nombre` | VARCHAR(40) | — | NOT NULL, UNIQUE | — | Nombre de la categoria: lacteos, aseo, granos |
| `descripcion` | VARCHAR(120) | — | — | — | Detalle opcional de que agrupa |

## proveedor

| Columna | Tipo | Llave | Restricciones | Referencia | Descripción |
|---|---|---|---|---|---|
| `id_proveedor` | INT | PK | IDENTITY | — | Identificador unico del proveedor |
| `nit` | VARCHAR(20) | — | NOT NULL, UNIQUE | — | Numero de identificacion tributaria |
| `nombre` | VARCHAR(80) | — | NOT NULL | — | Razon social del proveedor |
| `telefono` | VARCHAR(15) | — | — | — | Telefono de contacto |
| `contacto` | VARCHAR(80) | — | — | — | Persona con la que se trata |
| `activo` | BOOLEAN | — | NOT NULL, DEFAULT true | — | Falso si ya no se le compra |

## producto

| Columna | Tipo | Llave | Restricciones | Referencia | Descripción |
|---|---|---|---|---|---|
| `id_producto` | INT | PK | IDENTITY | — | Identificador unico del producto |
| `codigo_barras` | VARCHAR(20) | — | NOT NULL, UNIQUE | — | Codigo que lee el escaner en caja |
| `nombre` | VARCHAR(80) | — | NOT NULL | — | Nombre con el que se muestra en pantalla |
| `precio_venta` | NUMERIC(10,2) | — | NOT NULL, CHECK | — | Precio actual al publico |
| `stock_minimo` | INT | — | NOT NULL, CHECK, DEFAULT 5 | — | Cantidad bajo la cual se avisa al administrador |
| `perecedero` | BOOLEAN | — | NOT NULL, DEFAULT false | — | Verdadero si caduca y exige control de lote |
| `activo` | BOOLEAN | — | NOT NULL, DEFAULT true | — | Falso retira el producto sin borrar sus ventas |
| `id_categoria` | INT | FK | NOT NULL | `categoria.id_categoria` | Categoria a la que pertenece |

## lote

| Columna | Tipo | Llave | Restricciones | Referencia | Descripción |
|---|---|---|---|---|---|
| `id_lote` | INT | PK | IDENTITY | — | Identificador unico del lote |
| `numero_lote` | VARCHAR(30) | — | NOT NULL | — | Numero impreso en el empaque |
| `fecha_vencimiento` | DATE | — | — | — | Fecha de caducidad; vacia si no es perecedero |
| `cantidad_disponible` | INT | — | NOT NULL, CHECK, DEFAULT 0 | — | Unidades que quedan de este lote |
| `fecha_ingreso` | DATE | — | NOT NULL, DEFAULT CURRENT_DATE | — | Dia en que entro la mercancia |
| `id_producto` | INT | FK | NOT NULL | `producto.id_producto` | Producto del que es este lote |
| `id_proveedor` | INT | FK | NOT NULL | `proveedor.id_proveedor` | Proveedor que lo suministro |

Restricciones de tabla:

- `CONSTRAINT uq_lote_numero UNIQUE (id_producto, numero_lote)`

## venta

| Columna | Tipo | Llave | Restricciones | Referencia | Descripción |
|---|---|---|---|---|---|
| `id_venta` | INT | PK | IDENTITY | — | Identificador unico de la venta |
| `fecha_hora` | TIMESTAMPTZ | — | NOT NULL, DEFAULT now() | — | Momento en que se cerro la venta |
| `total` | NUMERIC(12,2) | — | NOT NULL, CHECK, DEFAULT 0 | — | Suma de los subtotales del detalle |
| `estado` | VARCHAR(10) | — | NOT NULL, CHECK, DEFAULT 'activa' | — | Situacion de la venta |
| `id_usuario` | INT | FK | NOT NULL | `usuario.id_usuario` | Cajero que la registro |

## factura

| Columna | Tipo | Llave | Restricciones | Referencia | Descripción |
|---|---|---|---|---|---|
| `id_factura` | INT | PK | IDENTITY | — | Identificador unico de la factura |
| `numero` | VARCHAR(20) | — | NOT NULL, UNIQUE | — | Numero consecutivo del comprobante |
| `fecha_emision` | TIMESTAMPTZ | — | NOT NULL, DEFAULT now() | — | Momento de emision |
| `id_venta` | INT | FK | NOT NULL, UNIQUE | `venta.id_venta` | Venta que respalda; unica por venta |

## anulacion

| Columna | Tipo | Llave | Restricciones | Referencia | Descripción |
|---|---|---|---|---|---|
| `id_anulacion` | INT | PK | IDENTITY | — | Identificador unico de la anulacion |
| `motivo` | VARCHAR(200) | — | NOT NULL | — | Razon por la que se anulo |
| `fecha_hora` | TIMESTAMPTZ | — | NOT NULL, DEFAULT now() | — | Momento de la anulacion |
| `id_venta` | INT | FK | NOT NULL, UNIQUE | `venta.id_venta` | Venta anulada; una sola vez |
| `id_usuario` | INT | FK | NOT NULL | `usuario.id_usuario` | Quien autorizo la anulacion |

## detalle_venta

| Columna | Tipo | Llave | Restricciones | Referencia | Descripción |
|---|---|---|---|---|---|
| `id_venta` | INT | FK | NOT NULL | `venta.id_venta` | Venta a la que pertenece la linea |
| `id_producto` | INT | FK | NOT NULL | `producto.id_producto` | Producto vendido en la linea |
| `cantidad` | INT | — | NOT NULL, CHECK | — | Unidades vendidas |
| `precio_unitario` | NUMERIC(10,2) | — | NOT NULL, CHECK | — | Precio del producto el dia de la venta |
| `subtotal` | NUMERIC(12,2) | — | NOT NULL, CHECK | — | Cantidad por precio unitario |

Restricciones de tabla:

- `CONSTRAINT pk_detalle_venta PRIMARY KEY (id_venta, id_producto)`

