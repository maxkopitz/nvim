# nvim changes for editing dotfiles / Hyprland

Handoff for making nvim good at editing the files planned in `~/dotfiles/docs/hyprland-plan.md`: Lua modules, hyprlang `.conf`, waybar CSS/JSONC, mako INI, TOML, bash scripts, and chezmoi `.tmpl` templates.

**Where the work happens:** everything here is in this repo (`~/.config/nvim`), except step 3's `.luarc.json`, which goes in the dotfiles repo (`~/dotfiles`, managed by chezmoi).

**Current state (checked 2026-12-19):**

- nvim v0.13.0, lazy.nvim, plugin specs in `lua/kopwithit/plugins/`
- `nvim-treesitter` is pinned to the **`main`** branch (`lazy-lock.json`)
- No treesitter parsers are installed (`~/.local/share/nvim/site/parser/` is empty)
- `tree-sitter-cli` isn't installed
- LSP: mason + mason-lspconfig + nvim-lspconfig, cmp, conform (with no formatters configured)
- Colorscheme: rose-pine

---

## 1. Fix treesitter (highest impact)

**Problem:** `lua/kopwithit/plugins/treesitter.lua` passes `opts = { ensure_installed = {...} }`. That's the old `master` branch API. On `main`:
- `setup()` only takes `install_dir`, so `ensure_installed` is silently ignored.
- Highlighting isn't turned on automatically. You start it per buffer with `vim.treesitter.start()`.
- Building parsers requires `tree-sitter-cli` (0.26.1+, from the package manager, **not npm**).

Right now only nvim's bundled parsers (Lua, Markdown, Vimdoc, …) get treesitter highlighting.

**Steps:**
- [x] Install the CLI on Arch: `sudo pacman -S tree-sitter-cli`. Add it to `~/dotfiles/pkglist.txt`. On macOS: `brew install tree-sitter-cli` + Brewfile.
- [x] Replace the spec in `treesitter.lua`. Drop the large commented-out textobjects block, which is also `master`-only:
  ```lua
  return {
    {
      "nvim-treesitter/nvim-treesitter",
      branch = "main",
      lazy = false,
      build = ":TSUpdate",
      config = function()
        require("nvim-treesitter").install({
          -- existing
          "bash", "c", "cpp", "html", "javascript", "json", "lua",
          "markdown", "markdown_inline", "python", "query", "rust",
          -- new, for dotfiles
          "css",       -- waybar style.css, walker theme
          "ini",       -- mako config
          "toml",      -- .chezmoidata/colors.toml, alacritty
          "hyprlang",  -- hyprlock / hypridle / hyprpaper .conf
          "gotmpl",    -- chezmoi {{ }} templates
        })
        vim.api.nvim_create_autocmd("FileType", {
          callback = function(ev) pcall(vim.treesitter.start, ev.buf) end,
        })
      end,
    },
  }
  ```
  Waybar's `config.jsonc` uses the `json` parser (there's no separate `jsonc` parser in nvim-treesitter).
- [x] Optional: treesitter indentation, `vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"` in the same autocmd.
- [x] Optional: textobjects (`af`/`if` etc.) are now a separate plugin, `nvim-treesitter/nvim-treesitter-textobjects` (also `main` branch, different API).

**Verify:** `:checkhealth nvim-treesitter` shows the parsers installed; open a `hypridle.conf` and `:InspectTree` shows a tree.

## 2. chezmoi.vim: filetypes and template highlighting for source files

**Problem:** nvim doesn't recognise chezmoi source names. `dot_config/hypr/colors.lua.tmpl` isn't detected as Lua, and `{{ }}` isn't highlighted.

- [x] Add a plugin spec (e.g. `lua/kopwithit/plugins/chezmoi.lua`):
  ```lua
  return {
    "alker0/chezmoi.vim",
    lazy = false, -- must load before filetype detection
    init = function()
      vim.g["chezmoi#use_tmp_buffer"] = 1
      vim.g["chezmoi#source_dir_path"] = vim.env.HOME .. "/dotfiles" -- non-default source dir
    end,
  }
  ```
- [x] Optional, later: `xvzc/chezmoi.nvim` adds a Telescope picker for managed files and apply-on-save. `chezmoi edit --watch` already covers apply-on-save.

**Verify:** open `~/dotfiles/dot_zshrc.tmpl`. `:set ft?` should show zsh with template highlighting, and `executable_*` scripts should get their real filetype.

## 3. lua_ls with the Hyprland API stubs

Hyprland ships generated type stubs at `/usr/share/hypr/stubs/hl.meta.lua`. If lua_ls loads them, you get completion, hover docs and type checks for `hl.bind`, `hl.dsp.*`, `hl.config`, etc., and no `undefined global 'hl'` warnings.

Hyprland links the system `lua` package, which is **Lua 5.5** (5.5.1), not LuaJIT.

- [x] **In the dotfiles repo**, create `dot_config/hypr/.luarc.json`:
  ```json
  {
    "runtime.version": "Lua 5.5",
    "workspace.library": ["/usr/share/hypr/stubs"],
    "workspace.checkThirdParty": false
  }
  ```
  chezmoi never deploys source entries starting with `.`, so this stays in the repo. lua_ls uses it as the root when you edit in `~/dotfiles/dot_config/hypr/`. If your lua_ls version rejects `"Lua 5.5"`, use `"Lua 5.4"`.
- [x] **In the nvim repo**, scope the existing `lua_ls` handler in `lsp.lua`: **not needed** (verified 2026-12-19). Headless nvim opened in `dot_config/hypr/binds.lua` shows `lua_ls` rooted at `~/dotfiles/dot_config/hypr`, picking up `.luarc.json`. Hover on `hl.bind` shows the stub docs, and `vim` is an undefined global there (no nvim completion). The live client settings contain only `codeLens`/`hint`: none of the handler's LuaJIT / `globals = { 'vim' }` / runtime-library settings are applied.
  **Why:** `mason-lspconfig.nvim` is on the `main` branch, which has no `handlers` option. The whole `handlers = { ... }` table in `lsp.lua` (default, `zls`, `lua_ls`) is dead code, and servers start with plain nvim-lspconfig defaults.
- [ ] Side note, now more relevant: because the handlers never run, `capabilities` (cmp) isn't passed to any server, and the `zls` root settings and Lua format settings aren't applied. Fix by migrating to `vim.lsp.config()` + `vim.lsp.enable()` (and `vim.lsp.config("*", { capabilities = ... })`). Not required for the Hyprland work.

**Verify:** in `dot_config/hypr/binds.lua`, hover `hl.bind` (`K`) shows the stub docs, and `hl.dsp.` completes.

## 4. LSPs and formatters for the other file types

- [ ] Add to mason-lspconfig `ensure_installed`:
  - `bashls`: scripts in `dot_local/scripts/` (`shellcheck` linting runs through it, so install `shellcheck` via mason or pacman too)
  - `jsonls`: waybar `config.jsonc`
  - `cssls`: waybar / walker CSS
  - `taplo`: TOML
  - Optional: `hyprls`, a community LSP for hyprlang `.conf` (completion of option names). Mason may not have it; check `:Mason` or install from AUR.
- [ ] Fill in conform's empty `formatters_by_ft`:
  ```lua
  formatters_by_ft = {
    lua  = { "stylua" },
    sh   = { "shfmt" },
    bash = { "shfmt" },
    css  = { "prettier" },
    json = { "prettier" },
    jsonc = { "prettier" },
    toml = { "taplo" },
  },
  ```
  Install the tools via `:Mason` (`stylua`, `shfmt`, `prettier`). Add a format keybind or `format_on_save` if you want one; nothing calls conform right now.
- [ ] Check for a conflict: `lua_ls`'s built-in formatter and `stylua` could both format Lua. Today the `format.enable = true` in `lsp.lua` isn't applied (handlers are dead code, see step 3), but it would be after the `vim.lsp.config()` migration. Pick one then.

---

## Later improvements (not needed now)

- **`brenoprata10/nvim-highlight-colors`**: shows hex / `rgb()` colors inline. Useful when editing `colors.toml` and waybar CSS. Hyprland's `rgba(33ccffee)` style (hex inside `rgba()`) probably won't be detected.
- **`folke/tokyonight.nvim`**: switch from rose-pine to match the Tokyo Night palette from Phase 2 of `~/dotfiles/docs/hyprland-plan.md`. nvim can't read chezmoi data, so this is a manual change.
- **`xvzc/chezmoi.nvim`**: see step 2.

## Suggested order

1 (treesitter) → 2 (chezmoi.vim) → 3 (lua_ls stubs, before starting Phase 0 of the Hyprland plan) → 4 as you reach each file type.
