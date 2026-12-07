# SGME · Sistema de Gestión Minimarket Express

Sistema de gestión para un minimarket de barrio, donde hoy las ventas se
anotan a mano en un cuaderno y el inventario se lleva en una hoja de cálculo.
Lo usan dos perfiles: el **cajero**, que vende, y el **administrador**, que
además gestiona productos, lotes, proveedores, usuarios y anulaciones.

Este repositorio reúne el proyecto formativo completo: el análisis, el modelo
de datos, el prototipo y la interfaz gráfica.

## Autor

- **Aprendiz:** Daniel Felipe González Sabogal
- **Ficha:** 3389057
- **Programa:** Tecnología en Análisis y Desarrollo de Software
- **Institución:** Servicio Nacional de Aprendizaje · SENA
- **Centro:** Centro Latinoamericano de Especies Menores
- **Instructor:** Mauricio Fernández

## Enlaces

- **Repositorio:** https://github.com/fgs1998fgs/SGME-UI
- **Interfaz publicada:** https://fgs1998fgs.github.io/SGME-UI/

## Tecnologías

| Capa | Herramienta | Por qué |
|---|---|---|
| Interfaz | HTML5, CSS3 y JavaScript sin frameworks | Lo exige el proyecto formativo y evita dependencias |
| Datos | PostgreSQL 16 sobre Supabase | Motor relacional gratuito con editor SQL en la web |
| Diagramas | draw.io | Formato abierto y editable, versionable junto al código |
| Control de versiones | Git y GitHub | Historial distribuido y revisión por pull request |
| Publicación | GitHub Pages | Publica la interfaz desde la propia rama `main` |

## Cómo ejecutar

No hace falta instalar nada ni compilar: la interfaz es estática.

1. Clonar el repositorio:

   ```
   git clone https://github.com/fgs1998fgs/SGME-UI.git
   cd SGME-UI
   ```

2. Abrir `index.html` con doble clic en cualquier navegador.

3. Si prefiere servirlo en lugar de abrirlo como archivo:

   ```
   python -m http.server 8788
   ```

   y entrar a `http://localhost:8788`.

4. Entrar al sistema con las credenciales de demostración, que son ficticias
   porque no hay base de datos conectada: documento `1012345678`, contraseña
   `sgme2026`.

También puede verse sin descargar nada en
<https://fgs1998fgs.github.io/SGME-UI/>.

## Estructura

| Ruta | Qué es |
|---|---|
| `index.html` y las demás `.html` | Las 18 pantallas del sistema |
| `plantilla.html` | Estructura común de la que parte toda pantalla |
| `componentes.html` | Guía de estilos: cada componente con sus estados |
| `styles.css` | Única hoja de estilos, con las variables en `:root` |
| `prototipo/` | Mockups de baja fidelidad en escala de grises, navegables |
| `caso.md` | El caso de estudio del minimarket |
| `AGENTS.md` | Reglas que el agente de codificación lee en cada sesión |
| `docs/historias.md` | 14 historias de usuario con criterios y prioridad MoSCoW |
| `docs/requisitos.md` | 44 requisitos funcionales con trazabilidad a su historia |
| `docs/componentes.md` | Los componentes reutilizables y dónde aparece cada uno |
| `docs/navegacion.md` | Mapa de navegación en Mermaid |
| `docs/estandares.md` | Estándares de codificación, ramas y commits del proyecto |
| `docs/modelo-datos/` | Los cuatro modelos, el diccionario y el script SQL |
| `docs/diagramas/` | Mapa de contexto y mapa de navegación en draw.io |

## Modelo de datos

Nueve tablas en PostgreSQL: `usuario`, `categoria`, `proveedor`, `producto`,
`lote`, `venta`, `factura`, `anulacion` y `detalle_venta`.

- [`docs/modelo-datos/esquema.sql`](docs/modelo-datos/esquema.sql) — el script
  completo, con restricciones e índices
- [`docs/modelo-datos/diccionario-de-datos.md`](docs/modelo-datos/diccionario-de-datos.md)
  — las 51 columnas con su tipo, restricciones y descripción
- Los cuatro modelos: conceptual, lógico, entidad-relación y relacional

## Alcance

**Incluido:** el análisis del proyecto, las historias y requisitos, el modelo
de datos, el prototipo de baja fidelidad y las 18 pantallas de la interfaz.

**Fuera del alcance:** no hay backend ni conexión real a la base de datos. Los
datos que aparecen en las pantallas son ficticios y están escritos en el
propio HTML. No se implementan pagos en línea ni facturación electrónica.

## Convenciones

Las reglas de nombres, ramas, commits y formato están en
[`docs/estandares.md`](docs/estandares.md) y se aplican en el historial de este
repositorio.
