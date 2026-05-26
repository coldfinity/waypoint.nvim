local M = {}
local store = require("waypoint.store")

local function render(buf, todos)
    vim.bo[buf].modifiable = true
    local lines = {}
    if #todos == 0 then
        lines = { "  No todos. Press 'a' to add one." }
    else
        for i, todo in ipairs(todos) do
            local icon = todo.done and "[x]" or "[ ]"
            lines[i] = string.format(" %s %s", icon, todo.text)
        end
    end
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
    vim.bo[buf].modifiable = false
end

local function first_key(k)
    return type(k) == "table" and k[1] or k
end

local function map(buf, key, fn)
    if not key then return end
    local keys = type(key) == "table" and key or { key }
    for _, k in ipairs(keys) do
        vim.keymap.set("n", k, fn, { buffer = buf, nowait = true })
    end
end

local function build_hint(keys, width)
    local k = keys
    local text = string.format(
        " %s: add  %s: toggle  %s: edit  %s: delete  %s/%s: move  %s: close",
        first_key(k.add), first_key(k.toggle), first_key(k.edit),
        first_key(k.delete), first_key(k.move_up), first_key(k.move_down),
        first_key(k.close)
    )
    return text .. string.rep(" ", math.max(0, width - #text))
end

function M.open(config)
    local keys = config.keys
    local todos = store.load()
    local width = config.width
    local height = math.max(#todos + 2, config.height)
    local row = math.floor((vim.o.lines - height) / 2)
    local col = math.floor((vim.o.columns - width) / 2)

    local buf = vim.api.nvim_create_buf(false, true)
    vim.bo[buf].filetype = "waypoint"

    local win = vim.api.nvim_open_win(buf, true, {
        relative = "editor",
        width = width,
        height = height,
        row = row,
        col = col,
        style = "minimal",
        border = "rounded",
        title = " Waypoint: " .. vim.fn.fnamemodify(vim.fn.getcwd(), ":t") .. " ",
        title_pos = "center",
    })

    local hint_buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_buf_set_lines(hint_buf, 0, -1, false, { build_hint(keys, width) })
    vim.api.nvim_open_win(hint_buf, false, {
        relative = "editor",
        width = width,
        height = 1,
        row = row + height + 1,
        col = col,
        style = "minimal",
        border = "rounded",
        focusable = false,
    })

    render(buf, todos)

    local function refresh()
        todos = store.load()
        render(buf, todos)
    end

    -- add
    map(buf, keys.add, function()
        local new_idx = #todos + 1
        todos[new_idx] = { text = "", done = false }
        vim.bo[buf].modifiable = true
        vim.api.nvim_buf_set_lines(buf, new_idx - 1, new_idx - 1, false, { " [ ]  " })
        vim.bo[buf].modifiable = false
        vim.api.nvim_win_set_cursor(win, { new_idx, #" [ ]  " })
        vim.bo[buf].modifiable = true
        vim.cmd("startinsert!")

        vim.api.nvim_create_autocmd("InsertLeave", {
            buffer = buf,
            once = true,
            callback = function()
                local line = vim.api.nvim_buf_get_lines(buf, new_idx - 1, new_idx, false)[1] or ""
                local text = line:gsub("^%s*%[.%]%s*", ""):gsub("^%s+", "")
                if text ~= "" then
                    todos[new_idx].text = text
                else
                    table.remove(todos, new_idx)
                end
                store.save(todos)
                vim.bo[buf].modifiable = false
                refresh()
            end,
        })
    end)

    -- toggle done
    map(buf, keys.toggle, function()
        local idx = vim.api.nvim_win_get_cursor(win)[1]
        if todos[idx] then
            todos[idx].done = not todos[idx].done
            store.save(todos)
            refresh()
        end
    end)

    -- delete
    map(buf, keys.delete, function()
        local idx = vim.api.nvim_win_get_cursor(win)[1]
        if todos[idx] then
            table.remove(todos, idx)
            store.save(todos)
            refresh()
        end
    end)

    -- move up
    map(buf, keys.move_up, function()
        local idx = vim.api.nvim_win_get_cursor(win)[1]
        if idx > 1 and todos[idx] then
            todos[idx], todos[idx - 1] = todos[idx - 1], todos[idx]
            store.save(todos)
            refresh()
            vim.api.nvim_win_set_cursor(win, { idx - 1, 0 })
        end
    end)

    -- move down
    map(buf, keys.move_down, function()
        local idx = vim.api.nvim_win_get_cursor(win)[1]
        if idx < #todos and todos[idx] then
            todos[idx], todos[idx + 1] = todos[idx + 1], todos[idx]
            store.save(todos)
            refresh()
            vim.api.nvim_win_set_cursor(win, { idx + 1, 0 })
        end
    end)

    -- edit
    map(buf, keys.edit, function()
        local idx = vim.api.nvim_win_get_cursor(win)[1]
        if not todos[idx] then return end
        vim.bo[buf].modifiable = true
        vim.api.nvim_win_set_cursor(win, { idx, #" [ ]  " })
        vim.cmd("startinsert!")

        vim.api.nvim_create_autocmd("InsertLeave", {
            buffer = buf,
            once = true,
            callback = function()
                local line = vim.api.nvim_buf_get_lines(buf, idx - 1, idx, false)[1] or ""
                local text = line:gsub("^%s*%[.%]%s*", ""):gsub("^%s+", "")
                if text ~= "" then
                    todos[idx].text = text
                end
                store.save(todos)
                vim.bo[buf].modifiable = false
                refresh()
                vim.api.nvim_win_set_cursor(win, { idx, 0 })
            end,
        })
    end)

    -- close
    local function close()
        if vim.api.nvim_win_is_valid(win) then vim.api.nvim_win_close(win, true) end
        if vim.api.nvim_buf_is_valid(hint_buf) then vim.api.nvim_buf_delete(hint_buf, { force = true }) end
    end
    map(buf, keys.close, close)

    vim.api.nvim_create_autocmd("WinClosed", {
        pattern = tostring(win),
        once = true,
        callback = function()
            if vim.api.nvim_buf_is_valid(hint_buf) then
                vim.api.nvim_buf_delete(hint_buf, { force = true })
            end
        end,
    })
end

return M
