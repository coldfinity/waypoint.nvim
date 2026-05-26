local M = {}

local defaults = {
    width = 70,
    height = 15,
    keymap = "<leader>td",
    data_dir = vim.fn.stdpath("data") .. "/waypoint",
    keys = {
        add       = "a",
        toggle    = "<CR>",
        edit      = "e",
        delete    = "d",
        move_up   = "K",
        move_down = "J",
        close     = { "q", "<Esc>" },
    },
}

local config = {}

function M.setup(opts)
    config = vim.tbl_deep_extend("force", defaults, opts or {})
    require("waypoint.store").setup(config)

    if config.keymap and config.keymap ~= false then
        vim.keymap.set("n", config.keymap, M.open, { desc = "Open Waypoint todos" })
    end
end

function M.open()
    if vim.tbl_isempty(config) then
        M.setup({})
    end
    require("waypoint.ui").open(config)
end

return M
