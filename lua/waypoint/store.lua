local M = {}

local config = {}

function M.setup(cfg)
    config = cfg
end

local function get_todo_file()
    local cwd = vim.fn.getcwd()
    local key = cwd:gsub("[/\\]", "_"):gsub("^_", "")
    return config.data_dir .. "/" .. key .. ".json"
end

function M.load()
    vim.fn.mkdir(config.data_dir, "p")
    local path = get_todo_file()
    local f = io.open(path, "r")
    if not f then return {} end
    local content = f:read("*a")
    f:close()
    return vim.json.decode(content) or {}
end

function M.save(todos)
    vim.fn.mkdir(config.data_dir, "p")
    local path = get_todo_file()
    local f = io.open(path, "w")
    if f then
        f:write(vim.json.encode(todos))
        f:close()
    end
end

return M
