# Tutorial práctico de Neovim + LazyVim

Tiempo estimado: 1 hora para lo esencial, una semana de uso diario para que se vuelva automático.
La tecla **líder** es la **barra espaciadora** (`<leader>` = `Espacio`).

> Regla de oro: si olvidás un atajo, presioná `Espacio` y esperá medio segundo.
> **which-key** muestra un menú con todo lo disponible. También podés buscar cualquier atajo con `Espacio s k`.

---

## 0. Cómo abrir tu IDE

```bash
cd ~/projects/mi-proyecto
nvim .          # abre Neovim con el árbol de archivos
```

Dentro de Neovim:

| Comando | Qué hace |
| :--- | :--- |
| `:q` | Cerrar la ventana |
| `:wq` o `ZZ` | Guardar y cerrar |
| `:q!` | Cerrar sin guardar |
| `Espacio q q` | Salir de Neovim por completo |
| `Ctrl+s` | Guardar (funciona en cualquier modo) |

La primera vez, LazyVim instala plugins y servidores de lenguaje solo. Esperá a que termine.

---

## 1. Los modos (el concepto más importante)

Neovim no escribe texto siempre que tocás una tecla. Tiene **modos**:

| Modo | Cómo entrar | Para qué sirve |
| :--- | :--- | :--- |
| **Normal** | `Esc` (o `jk` en Insert) | Moverte y dar órdenes. Es tu modo "base" |
| **Insert** | `i`, `a`, `o` | Escribir texto |
| **Visual** | `v`, `V`, `Ctrl+v` | Seleccionar texto |
| **Comando** | `:` | Ejecutar comandos (`:w`, `:q`) |

**Hábito clave:** después de escribir, volvé a Normal con `jk` o `Esc`. Casi todo se hace desde ahí.

Formas de entrar a Insert:

| Tecla | Efecto |
| :--- | :--- |
| `i` / `a` | Escribir antes / después del cursor |
| `I` / `A` | Escribir al inicio / al final de la línea |
| `o` / `O` | Nueva línea debajo / arriba |

### Ejercicio 1
1. Abrí `nvim prueba.txt`. 2. Presioná `i`, escribí "hola mundo". 3. `Esc`. 4. `:wq`.

---

## 2. Moverte sin el mouse

Desde modo Normal:

| Tecla | Movimiento |
| :--- | :--- |
| `h` `j` `k` `l` | Izquierda, abajo, arriba, derecha |
| `w` / `b` | Palabra siguiente / anterior |
| `e` | Final de palabra |
| `0` / `^` / `$` | Inicio de línea / primer carácter / final de línea |
| `gg` / `G` | Inicio / final del archivo |
| `15G` | Ir a la línea 15 |
| `Ctrl+d` / `Ctrl+u` | Bajar / subir media pantalla (centra el cursor) |
| `{` / `}` | Párrafo anterior / siguiente |
| `%` | Saltar al par de `(` `)` `{` `}` |
| `f` + letra | Saltar a esa letra en la línea (`;` repite) |
| `s` + 2 letras | **Flash**: salta a cualquier lugar visible de la pantalla |

Un número antes multiplica: `5j` baja 5 líneas, `3w` avanza 3 palabras.

### Ejercicio 2
Abrí un archivo grande. Llegá a su final con `G`, volvé con `gg`, y practicá `w`, `b`, `$` y `0` durante 5 minutos. No uses las flechas.

---

## 3. Editar: operadores + movimientos (el "idioma" de Vim)

Vim funciona como una oración: **verbo + objeto**.

| Verbo | Significado |
| :--- | :--- |
| `d` | Borrar (delete, también corta) |
| `c` | Cambiar (borra y entra a Insert) |
| `y` | Copiar (yank) |
| `p` / `P` | Pegar después / antes |
| `>` / `<` | Indentar / desindentar |

Combinaciones:

| Comando | Resultado |
| :--- | :--- |
| `dw` | Borra hasta la siguiente palabra |
| `d$` o `D` | Borra hasta el final de la línea |
| `dd` | Borra la línea completa |
| `yy` | Copia la línea |
| `cw` | Cambia la palabra |
| `cc` | Cambia la línea completa |
| `ci"` | Cambia **dentro** de las comillas |
| `di(` | Borra el contenido entre paréntesis |
| `dap` | Borra el párrafo completo |
| `yiw` | Copia la palabra bajo el cursor |

`i` = "dentro de" y `a` = "alrededor de" (incluye los delimitadores).

Otros atajos de edición:

| Tecla | Efecto |
| :--- | :--- |
| `u` / `Ctrl+r` | Deshacer / rehacer |
| `.` | Repetir el último cambio |
| `x` | Borrar un carácter (sin pisar lo que copiaste) |
| `~` | Cambiar mayúscula/minúscula |
| `gcc` | Comentar / descomentar línea |
| `gc` (en Visual) | Comentar la selección |
| `Alt+j` / `Alt+k` | Mover la línea hacia abajo / arriba |
| `gsa` / `gsd` / `gsr` | Rodear / quitar / cambiar delimitadores (`mini.surround`, ej. `gsr"'`) |

### Ejercicio 3
En una línea como `const nombre = "Ana";`: ponete sobre `Ana` y escribí `ci"`, luego `Luis` y `Esc`. Probá `u` y `.`.

---

## 4. Modo Visual

| Tecla | Selecciona |
| :--- | :--- |
| `v` | Por caracteres |
| `V` | Por líneas |
| `Ctrl+v` | Por bloque (columnas) |

Con algo seleccionado: `d` borra, `y` copia, `>` indenta, `gc` comenta, `Esc` cancela.

---

## 5. Buscar dentro del archivo

| Tecla | Efecto |
| :--- | :--- |
| `/texto` + `Enter` | Buscar hacia adelante |
| `n` / `N` | Siguiente / anterior resultado |
| `*` | Buscar la palabra bajo el cursor |
| `Esc` | Quitar el resaltado |
| `:%s/viejo/nuevo/g` | Reemplazar en todo el archivo |
| `:%s/viejo/nuevo/gc` | Igual, pero preguntando cada vez |

---

## 6. El explorador de archivos (tu árbol de proyectos)

| Atajo | Acción |
| :--- | :--- |
| `Espacio e` | Abrir / cerrar el árbol |
| `j` / `k` | Moverte por el árbol |
| `Enter` o `l` | Abrir archivo o carpeta |
| `h` | Cerrar carpeta |
| `a` | Crear archivo (terminá con `/` para crear carpeta) |
| `r` | Renombrar |
| `d` | Borrar |
| `c` / `p` | Copiar / pegar |
| `m` | Mover |
| `.` | Entrar a la carpeta como raíz |
| `H` | Mostrar / ocultar archivos ocultos |
| `I` | Mostrar / ocultar archivos ignorados por git |
| `Tab` o `Ctrl+w w` | Cambiar entre el árbol y el editor |
| `?` | Ver todos los atajos del árbol |

### Ejercicio 4
`Espacio e`, creá un archivo con `a` (por ejemplo `src/hola.py`), abrilo con `Enter`, escribí algo, guardá con `Ctrl+s`.

---

## 7. Buscar archivos y texto en todo el proyecto

Este es el mayor ahorro de tiempo. Usa el buscador (Snacks Picker).

| Atajo | Acción |
| :--- | :--- |
| `Espacio Espacio` | **Buscar archivo por nombre** (fuzzy) |
| `Espacio /` | **Buscar texto en todo el proyecto** (grep) |
| `Espacio ,` | Cambiar entre archivos abiertos |
| `Espacio f r` | Archivos recientes |
| `Espacio s w` | Buscar la palabra bajo el cursor en el proyecto |
| `Espacio s s` | Buscar símbolos (funciones, clases) del archivo |
| `Espacio s h` | Buscar en la ayuda de Neovim |
| `Espacio s k` | Buscar un atajo de teclado |
| `Espacio s R` | Repetir la última búsqueda |

Dentro del buscador: escribí para filtrar, `Ctrl+j` / `Ctrl+k` (o flechas) para moverte, `Enter` para abrir, `Esc` para cancelar.

### Ejercicio 5
`Espacio Espacio`, escribí parte de un nombre de archivo y abrilo. Después `Espacio /` y buscá una función que sepas que existe.

---

## 8. Buffers y ventanas

Un **buffer** es un archivo abierto. Una **ventana** es una división de la pantalla.

| Atajo | Acción |
| :--- | :--- |
| `Shift+h` / `Shift+l` | Buffer anterior / siguiente |
| `Espacio b b` | Volver al buffer anterior |
| `Espacio b d` | Cerrar el buffer actual |
| `Espacio b o` | Cerrar los demás buffers |
| `Espacio -` | Dividir ventana horizontalmente |
| `Espacio \|` | Dividir ventana verticalmente |
| `Ctrl+h/j/k/l` | Moverte entre ventanas de Neovim **y paneles de tmux** |
| `Espacio w d` | Cerrar la ventana actual |
| `Espacio w m` | Maximizar / restaurar la ventana |

### Archivos fijados con Harpoon (proyectos grandes)

Para saltar directo entre los 3 o 4 archivos en los que estás trabajando ahora sin buscarlos cada vez:

| Atajo | Acción |
| :--- | :--- |
| `Espacio H` | Fijar el archivo actual en Harpoon |
| `Espacio h` | Abrir / editar la lista rápida de Harpoon |
| `Espacio 1` .. `Espacio 4` | Saltar directo al archivo 1..4 |

---

## 9. Programar: LSP, errores y formato

Con los servidores de lenguaje activos (Python, TypeScript/JS, HTML, CSS, Tailwind, Docker, SQL, JSON, YAML, TOML, Markdown):

| Atajo | Acción |
| :--- | :--- |
| `K` | Documentación del símbolo bajo el cursor |
| `g d` | Ir a la definición |
| `g r` | Ver referencias |
| `g I` | Ir a la implementación |
| `g y` | Ir a la definición del tipo |
| `Espacio c a` | **Acciones de código** (arreglos, imports) |
| `Espacio c r` | Renombrar símbolo en todo el proyecto (vista previa en vivo con `inc-rename`) |
| `Espacio c f` | Formatear el archivo |
| `Espacio c d` | Ver el error de la línea actual |
| `] d` / `[ d` | Siguiente / anterior diagnóstico |
| `Espacio x x` | Lista de todos los errores del proyecto |
| `Espacio c m` | Abrir Mason (instalar servidores y herramientas) |
| `Ctrl+Space` / `Tab` | Autocompletado: aceptar sugerencia |

El autocompletado aparece solo mientras escribís. Con `Ctrl+n` / `Ctrl+p` te movés por las sugerencias.

### Ejercicio 6
Abrí un `.py` o `.ts`. Escribí una variable mal a propósito, mirá el error subrayado, abrí `Espacio c d` y luego `Espacio c a` para ver si hay arreglo.

---

## 10. Git sin salir del editor

| Atajo | Acción |
| :--- | :--- |
| `Espacio g g` | Abrir **lazygit** (interfaz completa de git) |
| `Espacio g b` | Ver quién cambió cada línea (blame) |
| `Espacio g f` | Historial del archivo actual |
| `] h` / `[ h` | Siguiente / anterior cambio (hunk) |

Dentro de lazygit: `Espacio` marca/desmarca archivos, `c` hace commit, `P` hace push, `?` muestra ayuda, `q` sale.

---

## 11. Terminal integrada

| Atajo | Acción |
| :--- | :--- |
| `Ctrl+/` | Abrir / cerrar terminal flotante |
| `Esc Esc` | Pasar de modo terminal a modo Normal |

---

## 12. Mantenimiento del IDE

| Atajo / comando | Acción |
| :--- | :--- |
| `Espacio l` | Abrir **Lazy** (plugins): `U` actualiza todo, `S` sincroniza |
| `Espacio c m` | Abrir **Mason** (servidores de lenguaje) |
| `Espacio l x` | Abrir **Extras** de LazyVim (activar lenguajes) |
| `:checkhealth` | Diagnóstico de la instalación |
| `Espacio u` | Menú de opciones (números, wrap, etc.) |

Agregar un lenguaje nuevo: en [`lua/config/lazy.lua`](lua/config/lazy.lua) agregá una línea, por ejemplo
`{ import = "lazyvim.plugins.extras.lang.markdown" },` y reiniciá Neovim.

---

## 13. Plan de práctica de 7 días

| Día | Meta |
| :--- | :--- |
| 1 | Modos, `i`/`Esc`, guardar y salir, ejercicios 1 y 2 |
| 2 | Movimientos: `w b e 0 $ gg G`, `f`, `s` |
| 3 | Operadores: `dd yy p cw ci" di(`, `u` y `.` |
| 4 | Explorador (`Espacio e`) y buscador (`Espacio Espacio`, `Espacio /`) |
| 5 | Buffers y ventanas: `Shift+h/l`, `Espacio -`, `Espacio \|` |
| 6 | LSP: `gd`, `gr`, `K`, `Espacio c a`, `Espacio c r`, `Espacio x x` |
| 7 | Git con `Espacio g g` y trabajar un proyecto real solo con teclado |

**Consejos finales**
- Desactivá el mouse mentalmente: cada vez que lo uses, buscá el atajo equivalente.
- No memorices todo. Aprendé 3 atajos nuevos por día.
- Si te perdés: `Esc Esc Esc` te devuelve a Normal; `Espacio s k` busca cualquier atajo.
