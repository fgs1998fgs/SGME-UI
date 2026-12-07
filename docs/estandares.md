# Estándares de codificación · SGME

Reglas que sigue el proyecto **Sistema de Gestión Minimarket Express**. No son
una lista de buenas intenciones: cada regla se puede comprobar abriendo el
repositorio, y el historial de commits tiene que reflejarlas.

- **Proyecto:** SGME — Sistema de Gestión Minimarket Express
- **Aprendiz:** Daniel Felipe González Sabogal · Ficha 3389057
- **Programa:** Tecnología en Análisis y Desarrollo de Software · SENA
- **Plataforma de desarrollo:** HTML5, CSS3 y JavaScript sin frameworks;
  PostgreSQL sobre Supabase para los datos

---

## 1. Ramas

Formato `tipo/descripcion-corta`, en minúsculas, sin tildes y sin espacios.

| Tipo | Para qué | Ejemplo real del proyecto |
|---|---|---|
| `feature/` | Una funcionalidad nueva | `feature/reporte-vencimientos` |
| `fix/` | Corregir un defecto | `fix/total-factura` |
| `docs/` | Documentación del proyecto | `docs/modelo-de-datos` |
| `chore/` | Mantenimiento y configuración | `chore/gitignore` |

Reglas:

- `main` siempre debe quedar en un estado que se pueda abrir y mostrar.
- Nada se escribe directamente en `main` salvo configuración mínima.
- Una rama cubre un tema. Si necesita la palabra «y» para describirse, son dos.
- La rama se borra después de fusionarla, para que `git branch` liste solo
  trabajo en curso.

## 2. Commits

Convención **Conventional Commits**: `tipo: descripción en imperativo`.

Tipos permitidos en este proyecto:

| Tipo | Cuándo se usa |
|---|---|
| `feat` | Una pantalla o una capacidad nueva |
| `fix` | Se corrige un comportamiento equivocado |
| `docs` | Documentación, README, diagramas |
| `style` | Formato o presentación, sin cambiar la lógica |
| `refactor` | Se reorganiza sin cambiar lo que hace |
| `test` | Comprobaciones agregadas o ajustadas |
| `chore` | Configuración y tareas de mantenimiento |

Reglas:

- Imperativo: «agrega», no «agregué» ni «agregando».
- La descripción explica **qué** cambió, no repite el nombre del archivo.
- Un cambio, un commit. No se mezcla una corrección con una funcionalidad.
- Máximo 72 caracteres en la primera línea.
- Prohibidos: `cambios`, `arreglo`, `ya casi`, `subida final 2`.

```
Correcto    docs: agrega el diccionario de datos de las nueve tablas
Incorrecto  actualización
```

## 3. Nombres de archivos y carpetas

| Elemento | Regla | Ejemplo del proyecto |
|---|---|---|
| Páginas HTML | minúsculas, separadas por guion | `reporte-vencimientos.html` |
| Carpetas | minúsculas, una palabra si se puede | `prototipo/`, `docs/` |
| Imágenes y diagramas | minúsculas con guion, sin tildes | `modelo-conceptual.png` |
| Hoja de estilos | una sola, en la raíz | `styles.css` |

Prohibido en cualquier nombre: espacios, tildes, mayúsculas, y las palabras
`final`, `copia`, `v2`, `bueno`. Para eso existe el control de versiones.

## 4. HTML

- HTML5 semántico: `header`, `nav`, `main`, `section`, `form`, `table`, `footer`.
- Todo documento declara `lang="es"`.
- Cada campo de formulario lleva su `<label>` asociado con `for` e `id`.
- Ningún `id` se repite dentro de una misma página.
- Toda imagen lleva `alt`.
- Prohibido el atributo `style` en línea: el estilo vive en `styles.css`.
- Toda pantalla parte de `plantilla.html`.

## 5. CSS

- Una sola hoja, `styles.css`, con los colores declarados como variables en
  `:root`. Ningún color se escribe suelto dentro de una regla.
- Clases en minúsculas separadas por guion: `.tabla-datos`, `.boton-primario`.
- Ninguna pantalla define estilos propios. Si falta un componente, primero se
  agrega a `styles.css` y a `componentes.html`, y después se usa.
- El diseño responde a 375 px de ancho sin desbordamiento horizontal.

## 6. SQL

- Tablas en singular y en minúsculas: `producto`, no `Productos`.
- Columnas en `snake_case`: `fecha_vencimiento`, `precio_unitario`.
- Llave primaria `id_<tabla>`; llave foránea con el mismo nombre que la
  primaria a la que apunta.
- Toda restricción con nombre propio: `ck_lote_fechas`, `uq_lote_numero`.
- Cada columna lleva su comentario: el diccionario de datos se extrae del
  script, no se escribe aparte.

## 7. Exclusiones

El archivo `.gitignore` excluye dependencias, credenciales y archivos
generados. Nunca se versionan contraseñas, tokens ni cadenas de conexión.

> Si un secreto llegó al repositorio, borrarlo no lo elimina del historial:
> hay que rotar la credencial.

## 8. Formato

`.editorconfig` en la raíz fija el formato para todos los editores:

```ini
charset = utf-8
indent_style = space
indent_size = 2
end_of_line = lf
insert_final_newline = true
trim_trailing_whitespace = true
```

## 9. Documentación

- `README.md` obligatorio en la raíz, con descripción, autoría, instrucciones
  de ejecución, estructura y enlace del repositorio.
- `docs/` guarda el análisis: historias de usuario, requisitos, componentes,
  navegación, modelo de datos y estos estándares.
- `AGENTS.md` guarda las reglas que lee el agente de codificación en cada
  sesión. Lo que no está escrito ahí, no se respeta.

---

## Cómo se comprueba que estas reglas se cumplen

| Regla | Comando o lugar donde se verifica |
|---|---|
| Nombres de ramas | `git branch -a` |
| Formato de los commits | `git log --oneline` |
| Nombres de archivos | `git ls-files` |
| Exclusiones | `git status` no debe listar secretos ni dependencias |
| Formato del código | el `.editorconfig` lo aplica el editor |
