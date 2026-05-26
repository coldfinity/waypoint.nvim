if vim.g.loaded_waypoint then return end
vim.g.loaded_waypoint = true

vim.api.nvim_create_user_command("Waypoint", function()
    require("waypoint").open()
end, { desc = "Open Waypoint todo list" })
