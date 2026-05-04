# Plugins de LazyVim

Todos los plugins instalados en `~/.local/share/nvim/lazy/`.
Los marcados con ⚙️ tienen configuración personalizada en `lua/plugins/`.
Los marcados con ❌ están desactivados (`enabled = false`).

---

## 🎨 Colorschemes

| Plugin | Descripción | Config personalizada |
|--------|-------------|----------------------|
| `aktersnurra/no-clown-fiesta.nvim` | Tema minimalista sin colores "de payaso". **Activo actualmente.** | ⚙️ `transparent = true`, highlights personalizados en `VimEnter` |
| `folke/tokyonight.nvim` | Tema popular con variantes night/moon/storm/day | ⚙️ `style = "moon"`, `transparent = true`, colores de fondo personalizados |
| `catppuccin/nvim` | Tema pastel con variantes latte/frappe/macchiato/mocha | ⚙️ `mocha` con `base = "#101010"` |
| `ellisonleao/gruvbox.nvim` | Tema retro de alto contraste | ⚙️ `contrast = "hard"`, `transparent_mode = true` |
| `EdenEast/nightfox.nvim` | Familia de temas (nightfox, dawnfox, duskfox...) | ⚙️ estilos italic/bold, WinSeparator personalizado |
| `craftzdog/solarized-osaka.nvim` | Variante de Solarized con estética osaka | ⚙️ `bg = "#101010"` |
| `projekt0n/github-nvim-theme` | Temas que replican el look de GitHub | ⚙️ `transparent = true`, WinSeparator y borders personalizados |
| `metalelf0/base16-black-metal-scheme` | Tema oscuro heavy metal basado en base16 | Cargado pero sin colorscheme activo |
| `gmr458/cold.nvim` | Tema minimalista frío | Cargado pero sin colorscheme activo |
| `zenbones-theme/zenbones.nvim` | Familia de temas minimalistas y de bajo contraste | Requiere `rktjmp/lush.nvim` |

---

## 🖥️ UI

| Plugin | Descripción | Config personalizada |
|--------|-------------|----------------------|
| `folke/noice.nvim` | Reemplaza completamente la UI de mensajes, cmdline y popupmenu | ⚙️ Cmdline en modo clásico (bottom), icono `❯`, presets varios |
| `rcarriga/nvim-notify` | Sistema de notificaciones flotantes con animaciones | ⚙️ `timeout = 10000`, `render = "wrapped-compact"`, `stages = "fade_in_slide_out"`, bottom-up |
| `nvim-lualine/lualine.nvim` | Barra de estado inferior con secciones configurables | ⚙️ `globalstatus = true`, secciones: mode/branch/root_dir/noice/lazy-updates/diff/progress |
| `b0o/incline.nvim` | Mini-barra de nombre de archivo flotante por ventana | ⚙️ Muestra ruta relativa + icono filetype + diagnósticos, placement bottom-right |
| `nvimdev/dashboard-nvim` | Pantalla de inicio con acciones rápidas | ⚙️ Header `~ reggi6 ~`, acciones: Restore Session / Find Text / Config / Quit |
| `nvim-mini/mini.icons` | Iconos para plugins (alternativa a nvim-web-devicons) | Dependencia de oil.nvim |
| `nvim-tree/nvim-web-devicons` | Iconos de archivos/filetypes (requiere Nerd Font) | Dependencia de incline.nvim |
| `MunifTanjim/nui.nvim` | Librería de componentes UI (usado por noice.nvim) | Sin config propia |
| `akinsho/bufferline.nvim` | Tabs de buffers en la parte superior | ❌ Desactivado |
| `folke/edgy.nvim` | Layout manager para paneles laterales/inferiores | ❌ Desactivado |
| `uga-rosa/ccc.nvim` | Color picker y conversor de colores inline | ⚙️ `config = true` (defaults) |

---

## ✏️ Editor

| Plugin | Descripción | Config personalizada |
|--------|-------------|----------------------|
| `stevearc/oil.nvim` | File explorer que edita el filesystem como un buffer | ⚙️ `default_file_explorer = true`, `show_hidden = true`, keymaps personalizados (`<leader>ee`, `<leader>e|`, etc.) |
| `folke/flash.nvim` | Navegación rápida por el buffer con labels al saltar | Defaults de LazyVim |
| `MagicDuck/grug-far.nvim` | Search & replace en múltiples archivos con preview | Defaults de LazyVim |
| `folke/which-key.nvim` | Muestra popup de keybindings disponibles al escribir | Defaults de LazyVim |
| `lewis6991/gitsigns.nvim` | Indicadores de cambios git en el gutter + hunks interactivos | Defaults de LazyVim |
| `folke/trouble.nvim` | Lista de diagnósticos, referencias, quickfix mejorada | Defaults de LazyVim |
| `folke/todo-comments.nvim` | Resalta y lista comentarios TODO/HACK/BUG/FIX/NOTE | Defaults de LazyVim |
| `christoomey/vim-tmux-navigator` | Navegación seamless entre splits de nvim y paneles de tmux | ⚙️ `<C-h/j/k/l>` para moverse entre splits/panes |

---

## 💻 LSP

| Plugin | Descripción | Config personalizada |
|--------|-------------|----------------------|
| `neovim/nvim-lspconfig` | Configuraciones predefinidas para servidores LSP | Defaults de LazyVim (diagnósticos, inlay hints, keymaps) |
| `mason-org/mason.nvim` | Package manager para LSP servers, linters y formatters | Defaults de LazyVim |
| `mason-org/mason-lspconfig.nvim` | Bridge entre mason y lspconfig para auto-instalación | Defaults de LazyVim |
| `folke/lazydev.nvim` | Autocompletado y type checking para la config de Neovim en Lua | Defaults de LazyVim |

---

## 🔤 Autocompletado y Snippets

| Plugin | Descripción | Config personalizada |
|--------|-------------|----------------------|
| `Saghen/blink.cmp` | Motor de autocompletado moderno y rápido (reemplaza nvim-cmp en LazyVim) | Defaults de LazyVim |
| `rafamadriz/friendly-snippets` | Colección de snippets para múltiples lenguajes | Cargado automáticamente por blink.cmp |

---

## 🌳 Treesitter

| Plugin | Descripción | Config personalizada |
|--------|-------------|----------------------|
| `nvim-treesitter/nvim-treesitter` | Parsing incremental para syntax highlighting preciso, indentación y folds | Defaults de LazyVim |
| `nvim-treesitter/nvim-treesitter-textobjects` | Text objects basados en nodos Treesitter (funciones, clases, parámetros...) | Defaults de LazyVim |
| `windwp/nvim-ts-autotag` | Cierra y renombra automáticamente tags HTML/JSX | Defaults de LazyVim |
| `nvim-treesitter/nvim-treesitter-context` | Muestra el contexto del bloque actual en la parte superior | ❌ Desactivado (comentado) |

---

## 🧹 Coding Helpers

| Plugin | Descripción | Config personalizada |
|--------|-------------|----------------------|
| `nvim-mini/mini.pairs` | Auto-cierre de pares de caracteres (`"`, `(`, `[`, etc.) | Defaults de LazyVim |
| `nvim-mini/mini.ai` | Extiende los text objects `a`/`i` para argumentos, quotes, brackets... | Defaults de LazyVim |
| `folke/ts-comments.nvim` | Mejora el sistema de comentarios para lenguajes con sintaxis múltiple | Defaults de LazyVim |

---

## 📐 Formatting y Linting

| Plugin | Descripción | Config personalizada |
|--------|-------------|----------------------|
| `stevearc/conform.nvim` | Formateador asíncrono que integra herramientas externas (prettier, stylua, etc.) | Defaults de LazyVim |
| `mfussenegger/nvim-lint` | Linter asíncrono que reporta resultados vía `vim.diagnostic` | Defaults de LazyVim |

---

## 🔧 Utilidades

| Plugin | Descripción | Config personalizada |
|--------|-------------|----------------------|
| `folke/snacks.nvim` | Suite de utilidades: terminal flotante, notifier, picker, toggles, etc. | Defaults de LazyVim |
| `folke/persistence.nvim` | Guarda y restaura sesiones (buffers, layout de ventanas) | Defaults de LazyVim |
| `nvim-lua/plenary.nvim` | Librería de utilidades Lua (requerida por muchos plugins) | Sin config propia |

---

## 📝 Notas

- **Colorscheme activo:** `no-clown-fiesta`
- **File explorer:** `oil.nvim` (reemplaza neo-tree, que viene en LazyVim por defecto pero no está instalado aquí)
- **Tabs de buffers:** desactivados (`bufferline.nvim` con `enabled = false`)
- **Plugins instalados:** 49 en total en `~/.local/share/nvim/lazy/`
- **Config personalizada:** `~/.config/nvim/lua/plugins/` (ui.lua, editor.lua, colorscheme.lua, tmux-navigator.lua)
