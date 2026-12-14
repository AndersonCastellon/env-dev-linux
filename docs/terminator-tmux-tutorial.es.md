# Tutorial práctico: Terminator + tmux

Guía paso a paso basada en tu configuración actual ([`terminator/config`](../terminator/config) y [`tmux/.tmux.conf`](../tmux/.tmux.conf)).

---

## 1. La regla de oro: qué hace cada capa

- **Terminator** es el contenedor visual (fuente Nerd Font, transparencia, copiar/pegar, buscar, zoom de letra).
- **`tmux`** es el motor de persistencia (sesiones, tabs y splits que **siguen vivos** aunque cierres Terminator o se corte el SSH/Mosh).

**Regla práctica:** adentro de `tmux`, manejás todo (tabs, splits, zoom y cierre de paneles) con **`Alt + ...`**. Terminator no intercepta nada y solo se cierra a propósito con `Ctrl+Shift+Q`.

---

## 2. Administrar sesiones de `tmux` (por contexto o máquina)

Una **sesión** agrupa un conjunto de proyectos o tareas (por ejemplo: `trabajo`, `vps`, `estudio`).

| Comando | Qué hace |
| :--- | :--- |
| `tmux new -s trabajo` | Crea una sesión nueva llamada `trabajo` |
| `tmux new -A -s trabajo` | **Recomendado:** entra a `trabajo` si existe, o la crea si no |
| `tmux ls` | Lista todas las sesiones activas |
| `tmux attach -t trabajo` | Se reconecta a la sesión `trabajo` |
| `Alt + d` (dentro de tmux) | **Detach:** salís de la sesión dejando todo corriendo |
| `Ctrl+b` luego `s` | Lista todas las sesiones y te deja saltar de una a otra |
| `Ctrl+b` luego `$` | Renombra la sesión actual |
| `tmux kill-session -t nombre` | Elimina una sesión por completo |

---

## 3. Tabs por proyecto y layout de trabajo (`nvim` + agente + terminal)

La forma más cómoda de organizarte:
- **1 sesión** para tu trabajo diario (`tmux new -A -s trabajo`).
- **1 tab (ventana) por proyecto** (`frontend`, `api`, `env-dev-linux`, etc.).
- **Dentro de cada tab**, armás el layout de ese proyecto:

```text
+---------------------------+---------------------------+
|                           |                           |
|                           |    Agente de IA           |
|      nvim .               |    (claude / agy / codex) |
|      (código / IDE)       |                           |
|                           +---------------------------+
|                           |    Terminal de comandos   |
|                           |    (tests, git, docker)   |
+---------------------------+---------------------------+
```

### Cómo armar esa tab en 10 segundos
1. Creá una tab nueva en el proyecto: `cd ~/projects/mi-proyecto` y **`Alt + t`** (o renombrá la actual con **`Ctrl+b` luego `,`** al nombre del proyecto).
2. En el panel izquierdo abrí **`nvim .`**.
3. Presioná **`Alt + v`** → abre el panel derecho; lanzá tu agente (`claude`, `codex`, `agy`, `gentle-shell`).
4. Presioná **`Alt + s`** → divide abajo a la derecha; te queda la terminal para tests, logs o git.
5. Movete entre los 3 paneles con **`Ctrl + h/j/k/l`** y maximizá cualquiera temporalmente con **`Alt + z`**.

---

## 4. Atajos de `tmux` sin prefijo (uso diario)

Configurados en [`tmux/.tmux.conf`](../tmux/.tmux.conf):

### Tabs (ventanas por proyecto)
| Atajo | Acción |
| :--- | :--- |
| `Alt + t` | Crear una tab nueva en la carpeta actual |
| `Alt + q` | Cerrar la tab completa (pide confirmación `y/n`) |
| `Alt + 1..9` | Saltar directo a la tab 1..4 |
| `Alt + ←` / `Alt + →` | Tab anterior / siguiente |
| `Alt + Shift + ←` / `Alt + Shift + →` | Mover la tab actual a la izquierda / derecha (reordenar) |
| `Alt + <` / `Alt + >` | Igual que arriba (alternativa si el terminal no envía `Alt+Shift+flechas`) |
| `Ctrl+b` luego `,` | Renombrar la tab actual (ej. nombre del proyecto) |

### Splits (paneles dentro de la tab)
| Atajo | Acción |
| :--- | :--- |
| `Alt + v` | Dividir verticalmente (izq / der) en la carpeta actual |
| `Alt + s` | Dividir horizontalmente (arriba / abajo) en la carpeta actual |
| `Ctrl + h/j/k/l` | Moverte entre paneles de `tmux` **y splits de Neovim** |
| `Ctrl+b` luego `Ctrl+l` | Limpiar pantalla (`Ctrl+l` solo ahora mueve al panel derecho; también sirve `clear`) |
| `Alt + z` | **Zoom:** maximizar / restaurar el panel actual |
| `Alt + w` | Cerrar el panel actual (pide confirmación `y/n`) |
| `Ctrl+b` luego `Ctrl+flechas` | Redimensionar el panel actual |
| Clic con el mouse | Seleccionar panel o cambiar de tab en la barra inferior |

### Copiar, pegar y scrollback (50.000 líneas)
| Atajo | Acción |
| :--- | :--- |
| `Shift` + arrastrar en Terminator | Copia el texto visible con la selección nativa de Terminator |
| `Ctrl+b`, soltá, y después arrastrá | Fuerza la selección de `tmux` y copia al soltar, incluso si el agente usa el mouse |
| Arrastrar sin atajos | Conserva la selección del agente, si la ofrece. Si la app no captura el mouse, copia con `tmux` |
| `Ctrl + Alt + c` o `Ctrl+b`, luego `[` | Entrar en **modo copia/scroll** (`↑/↓`, `PgUp/PgDn`, `g/G`) |
| `v` → `Enter` (en modo copia) | Seleccionar con teclado, copiar y salir |
| `?texto` o `/texto` (en modo copia) | Buscar arriba / abajo en la salida (`n` / `N` para navegar) |
| `Ctrl + Alt + v` | Pegar desde el buffer de `tmux` |
| `Ctrl + Shift + V` | Pegar desde el portapapeles del escritorio en Terminator |

Si la copia de `tmux` solo aparece al pegar con `Ctrl + Alt + v`, la selección funcionó: lo que no llegó fue la copia al portapapeles del escritorio. En remoto, esa transferencia depende del cliente.

---

## 5. Atajos de Terminator (solo nivel de ventana)

Para evitar colisiones, Terminator solo conserva acciones de ventana:

| Atajo | Acción |
| :--- | :--- |
| `Ctrl + Shift + C` / `V` | Copiar / pegar del portapapeles de Linux |
| `Ctrl + +` / `Ctrl + -` / `Ctrl + 0` | Agrandar, achicar o resetear el tamaño de letra |
| `Ctrl + Shift + F` | Buscar texto en la ventana visible de Terminator |
| `F11` | Pantalla completa |
| `Ctrl + Shift + G` / `R` | Limpiar scrollback / resetear terminal trabada |
| `Ctrl + Shift + I` / `Q` | Nueva ventana / cerrar ventana completa de Terminator |

---

## 6. Resumen rápido

```text
SESIONES tmux   tmux new -A -s trabajo | tmux ls | Alt+d (detach) | Ctrl+b s (cambiar)
TABS (proy.)    Alt+t (nueva) | Alt+q (cerrar) | Ctrl+b , (renombrar) | Alt+1..9 / ←/→ (saltar) | Alt+Shift+←/→ (reordenar)
SPLITS          Alt+v (vert)  | Alt+s (horiz) | Alt+z (zoom) | Alt+w (cerrar) | Ctrl+hjkl
COPIA tmux      Mouse (auto)  | Ctrl+Alt+c (scroll/copiar) | Ctrl+Alt+v (pegar)
TERMINATOR      Ctrl++ / - / 0 (fuente) | Ctrl+Shift+F (buscar) | Ctrl+Shift+Q (cerrar)
ESCRITORIOS     Ctrl+Alt+hjkl / flechas (2x2) | Alt+Tab (ventanas)
```

---

## 7. Tema oscuro

- **tmux:** barra de estado minimalista (`colour235`/`colour39`) con los estilos nativos de mensajes y confirmaciones (franja inferior amarilla por defecto).
- **Terminator:** el perfil `default` usa fondo sólido `#000000` y texto `#cdd6f4` (sin transparencia).
- Requiere una Nerd Font (ya configurada: IosevkaTerm Nerd Font).
