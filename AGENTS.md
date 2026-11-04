# AGENTS.md

## Descripción del proyecto

Configuración personal de Neovim basada en [kickstart-modular.nvim](https://github.com/dam9000/kickstart-modular.nvim) (fork modular de [nvim-lua/kickstart.nvim](https://github.com/nvim-lua/kickstart.nvim)).

- **Lenguaje**: Lua (todo el código de configuración).
- **Versión de Neovim**: requiere la última *stable* o *nightly* (actualmente se usa v0.12.x).
- **Gestor de plugins**: `vim.pack` (nativo de Neovim ≥ 0.12). **No** hay lazy.nvim, packer ni ningún otro gestor.
- **Lockfile**: `nvim-pack-lock.json` fija las versiones de los plugins (ver `:help vim.pack-lockfile`). Actualmente está en `.gitignore` por herencia del repo upstream; el README recomienda versionarlo en forks personales.

## Estructura del repositorio

```
init.lua                      -- Punto de entrada: solo hace require de los 4 módulos base
lua/options.lua               -- Opciones de vim (leader, portapapeles, UI...)
lua/keymaps.lua               -- Keymaps básicos, diagnósticos y autocommands
lua/pack.lua                  -- Setup de vim.pack + autocommand PackChanged (builds de plugins)
lua/plugins.lua               -- Cargador: require de los módulos de plugins, en orden
lua/kickstart/health.lua      -- :checkhealth de kickstart
lua/kickstart/plugins/*.lua   -- Plugins base de kickstart (16 módulos)
lua/custom/plugins/init.lua   -- Auto-cargador: hace require de TODO *.lua de este directorio
lua/custom/plugins/*.lua      -- Plugins propios del usuario (render-markdown.lua, persistence.lua)
scripts/split_init.py         -- Script de mantenimiento para sincronizar con kickstart upstream
doc/kickstart.txt             -- Documentación de ayuda de kickstart
```

## Regla de oro: dónde añadir plugins

**Cualquier plugin que NO exista ya en la configuración se añade en `lua/custom/plugins/`, nunca en `lua/kickstart/`.** Así no se rompe ni se ensucia la configuración base de kickstart y se minimizan los conflictos al sincronizar con upstream.

- Para añadir un plugin nuevo: crea `lua/custom/plugins/<nombre>.lua`. **No hace falta registrarlo en ningún sitio**: `lua/custom/plugins/init.lua` recorre el directorio y carga automáticamente cualquier archivo `.lua` nuevo (excepto el propio `init.lua`). `lua/plugins.lua` ya incluye `require 'custom.plugins'`.
- Para activar un plugin opcional que **ya existe** en `lua/kickstart/plugins/` (`debug`, `indent_line`, `lint`): descomenta su línea `require 'kickstart.plugins.<nombre>'` en `lua/plugins.lua`.
  - **Ojo con `autopairs`**: no actives `kickstart.plugins.autopairs`; los pares automáticos ya los cubre `mini.pairs` (activado en `lua/kickstart/plugins/mini.lua`).
  - **neo-tree ya está activo** (`require 'kickstart.plugins.neo-tree'` en `lua/plugins.lua`), con config personalizada: toggle con `<leader>e`, ventana flotante, sigue el archivo actual y se auto-cierra al abrir un archivo.
- Para ajustar la configuración de un plugin base ya activo, edita su archivo en `lua/kickstart/plugins/` con cambios mínimos (estos archivos se sincronizan con upstream).

Plantilla para un plugin nuevo en `lua/custom/plugins/<nombre>.lua`:

```lua
-- <Descripción corta del plugin>
-- https://github.com/<owner>/<repo>

vim.pack.add {
  { src = 'https://github.com/<owner>/<repo>', version = vim.version.range '*' },
}

require('<modulo>').setup {
  -- opciones
}

-- vim: ts=2 sts=2 sw=2 et
```

Notas sobre el patrón:
- `vim.pack.add` acepta strings con la URL o tablas `{ src = ..., version = ... }`.
- Los módulos de `lua/kickstart/plugins/` usan el helper local `local function gh(repo) return 'https://github.com/' .. repo end`; en `custom` puedes usar URLs completas directamente (ver `render-markdown.lua` o `persistence.lua`).
- Si el plugin necesita un build post-instalación (p. ej. `make`), añade su caso al autocommand `PackChanged` de `lua/pack.lua`.

## Keymaps personalizados

Los keymaps se han personalizado respecto a kickstart base con convenciones tipo LazyVim (commit `e34f04c`). **Al añadir keymaps nuevos, respeta estos prefijos** (which-key los agrupa automáticamente):

- **LSP** (`lua/kickstart/plugins/lspconfig.lua` y `telescope.lua`): `gd` definición, `gD` declaración, `gI` implementación, `gy` definición de tipo, `gr` referencias, `<leader>rn` renombrar, `<leader>ca` code action. Los `gr*` por defecto de Neovim (`gra`, `grn`, `gri`...) se eliminan a propósito al final de `lspconfig.lua` (ver `:help lsp-defaults`).
- **Diagnósticos**: `<leader>xl` abre la location list (`lua/keymaps.lua`).
- **Sesiones** (`lua/custom/plugins/persistence.lua`): el prefijo `<leader>q` está reservado para persistence.nvim: `<leader>qs` restaurar sesión del directorio actual, `<leader>ql` última sesión, `<leader>qS` seleccionar sesión, `<leader>qd` no guardar la actual. No reutilices `<leader>q` para otra cosa.
- **Explorador de archivos**: `<leader>e` abre/cierra neo-tree (en vez de `\` como en kickstart base; el mapping interno de cierre también es `<leader>e`).

## Setup

Dependencias externas (Linux):

```sh
sudo apt install make gcc ripgrep fd-find tree-sitter-cli unzip git xclip   # Debian/Ubuntu
sudo pacman -S --noconfirm --needed gcc make git ripgrep fd tree-sitter-cli unzip neovim  # Arch
```

- Portapapeles: `xclip`/`xsel` (o equivalente).
- Nerd Font opcional; ya está activada con `vim.g.have_nerd_font = true` en `lua/options.lua`.
- Los LSP servers y herramientas (stylua, lua_ls...) los instala Mason automáticamente al arrancar.

Post-instalación: ejecutar `nvim` y `vim.pack` instalará todos los plugins declarados.

## Flujo de desarrollo

No hay servidor de desarrollo ni build: la "compilación" es arrancar Neovim.

- Verificar que la config carga sin errores: `nvim --headless "+lua print('ok')" +qa`
- Inspeccionar estado de plugins y actualizaciones pendientes: `:lua vim.pack.update(nil, { offline = true })`
- Actualizar plugins: `:lua vim.pack.update()` (`:write` aplica, `:quit` cancela)
- Salud de la configuración: `:checkhealth`
- Gestión de LSPs/herramientas: `:Mason`
- Añadir un LSP server: agregarlo a la tabla `servers` en `lua/kickstart/plugins/lspconfig.lua`; Mason lo instala solo vía `mason-tool-installer`. Actualmente están activos, además de los base, `ts_ls` y `dartls` (Flutter/Dart).
  - **Ojo con `dartls`**: viene incluido en el SDK de Dart/Flutter (`dart language-server`), así que Mason no puede instalarlo; se filtra de `ensure_installed` en el propio `lspconfig.lua`. Si añades otro LSP que Mason no gestione, añádelo a ese filtro.

## Testing y verificación

No existe suite de tests. La verificación antes de commitear es:

1. **La config carga**: `nvim --headless "+q" 2>&1` no debe imprimir errores.
2. **Formato**: `stylua --check .` debe pasar limpio. Para formatear: `stylua .`
   - Si `stylua` no está en el PATH del sistema, Mason lo instala en `~/.local/share/nvim/mason/bin/stylua`.
3. **Salud**: `:checkhealth` sin errores relevantes.

## Estilo de código

Definido en `.stylua.toml` (lo enforcea CI, ver abajo):

- Indentación de 2 espacios, finales de línea Unix, ancho de columna 160.
- Comillas simples preferidas (`quote_style = "AutoPreferSingle"`).
- Sin paréntesis en llamadas con un solo argumento string/tabla: `require 'options'`, `vim.pack.add { ... }`, `gh 'owner/repo'`.
- Colapsar statements simples en una línea (`collapse_simple_statement = "Always"`).
- Todo archivo `.lua` termina con la modeline: `-- vim: ts=2 sts=2 sw=2 et`
- Comentarios extensos estilo kickstart: se conservan las notas `NOTE:`, `TIP:`, `WARN:` y las referencias `:help X`.

## CI / Pull Requests

- Workflow: `.github/workflows/stylua.yml` ejecuta `stylua --check .` en PRs. **Ojo**: tiene la condición `if: github.repository == 'nvim-lua/kickstart.nvim'` heredada de upstream, así que en este fork no se ejecuta salvo que se quite/ajuste esa línea.
- El repo es personal (`github.com/fernandom06/nvim-config`); el template de PR de `.github/pull_request_template.md` solo advierte de no abrir PRs contra el repo padre por error.
- Commits: usa Conventional Commits con mensajes cortos y en inglés (p. ej. `feat: personalize keymaps and enable neo-tree`); describes el *qué* y, si no es obvio, el *por qué*.

## Sincronización con upstream

`scripts/split_init.py` regenera el árbol modular a partir del `init.lua` monolítico de kickstart:

```sh
python3 scripts/split_init.py --source <init.lua-de-upstream> --output-root <dir-salida> --write
python3 scripts/split_init.py --source <init.lua-de-upstream> --output-root <dir-salida> --check   # solo verifica
```

Es específico de este repo y entiende los marcadores `-- SECTION N:` del init.lua de upstream. Los archivos de `lua/custom/` nunca los toca.

## Troubleshooting

- **Error al arrancar tras un cambio**: `nvim --headless "+q" 2>&1` muestra el error con archivo y línea.
- **Plugin recién añadido no carga**: reinicia Neovim (vim.pack instala al arrancar); comprueba que el archivo está en `lua/custom/plugins/` y termina en `.lua`.
- **telescope-fzf-native / LuaSnip sin build**: necesitan `make`; el build lo dispara el autocommand `PackChanged` de `lua/pack.lua` tras instalar/actualizar.
- **Parsers de treesitter desactualizados**: `:TSUpdate` (también se ejecuta solo vía `PackChanged`).
- **LSP no arranca**: `:Mason` para ver el estado de instalación; `:LspInfo` / `:checkhealth lsp` para diagnóstico.
- **Formateo de Lua**: lo hace stylua vía conform.nvim; `lua_ls` tiene el formateo desactivado a propósito (ver `lspconfig.lua`).
- **Sesiones no se restauran**: persistence.nvim guarda la sesión automáticamente al salir de Neovim; restaura con `<leader>qs` (directorio actual), `<leader>ql` (última) o `<leader>qS` (selector). Usa `<leader>qd` justo antes de salir si NO quieres que se guarde la sesión actual.
- **`dartls` no aparece en Mason**: es esperado; viene con el SDK de Dart/Flutter, no lo instala Mason (ver `lspconfig.lua`).
