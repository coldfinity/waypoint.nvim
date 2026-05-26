# waypoint.nvim

A lightweight per-project todo list for Neovim. Each directory gets its own
persistent list stored as JSON in your Neovim data directory; open it, add
tasks, mark them done, reorder them, and close. No servers, no sync, no
dependencies.

![Neovim](https://img.shields.io/badge/Neovim-0.9%2B-green?logo=neovim)

## Features

- Per-directory todo lists that persist across sessions
- Floating window with a hint bar
- Add, edit, delete, toggle done, and reorder items
- Configurable keymap, window size, and data directory

## Keymaps (inside the window)

| Key       | Action              |
|-----------|---------------------|
| `a`       | Add a new todo      |
| `<Enter>` | Toggle done         |
| `e`       | Edit todo text      |
| `d`       | Delete todo         |
| `K`       | Move item up        |
| `J`       | Move item down      |
| `q / <Esc>` | Close window      |

## Installation

### lazy.nvim

```lua
{
  "coldfinity/waypoint.nvim",
  config = function()
    require("waypoint").setup({
      keymap = "<leader>td",
    })
  end,
}
```

### packer.nvim

```lua
use {
  "coldfinity/waypoint.nvim",
  config = function()
    require("waypoint").setup({
      keymap = "<leader>td",
    })
  end,
}
```

### vim-plug

```vim
Plug 'coldfinity/waypoint.nvim'
```

Then in your Lua config:

```lua
require("waypoint").setup({
  keymap = "<leader>td",
})
```

### vim.pack (Neovim 0.12+)

Add to your `init.lua`. Neovim will install the plugin on the next restart:

```lua
vim.pack.add({ 'https://github.com/coldfinity/waypoint.nvim' })
require("waypoint").setup({
  keymap = "<leader>td",
})
```

Pin to a specific version using a semver constraint or a branch/tag/commit:

```lua
vim.pack.add({
  {
    src     = 'https://github.com/coldfinity/waypoint.nvim',
    version = vim.version.range('1.0'),  -- latest v1.x tag
    -- version = 'main',                 -- or track a branch
  },
})
require("waypoint").setup({
  keymap = "<leader>td",
})
```

To update: run `vim.pack.update()`, review the confirmation buffer, then `:w`
to confirm or `:q` to discard.

### vim packages (built-in)

```sh
git clone https://github.com/coldfinity/waypoint.nvim \
  ~/.local/share/nvim/site/pack/plugins/start/waypoint.nvim
```

Then in your Lua config:

```lua
require("waypoint").setup({
  keymap = "<leader>td",
})
```

## Configuration

`setup()` is optional — calling `require("waypoint").open()` directly (or `:Waypoint`) works with the defaults below.

```lua
require("waypoint").setup({
  width = 70, -- window width
  height = 15, -- minimum window height
  keymap   = "<leader>td",                            -- set to false to disable
  data_dir = vim.fn.stdpath("data") .. "/waypoint",  -- where JSON files live
  keys = {
    add       = "a",
    toggle    = "<CR>",
    edit      = "e",
    delete    = "d",
    move_up   = "K",
    move_down = "J",
    close     = { "q", "<Esc>" },  -- accepts a string or a list of strings
  },
})
```

Set `keymap = false` (or omit `setup()` and map it yourself):

```lua
vim.keymap.set("n", "<leader>td", require("waypoint").open)
```

## Commands

| Command     | Description            |
|-------------|------------------------|
| `:Waypoint` | Open the todo window   |

## Requirements

- Neovim 0.9+
