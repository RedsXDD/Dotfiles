return {
    { "nvim-tree/nvim-web-devicons", enabled = false, optional = true },
    {
        "nvim-mini/mini.icons",
        event = "VeryLazy",
        opts = { style = (function() return vim.env.DISPLAY ~= nil and "glyph" or "ascii" end)() },
        init = function()
            ---@diagnostic disable-next-line: duplicate-set-field
            package.preload["nvim-web-devicons"] = function()
                -- needed since it will be false when loading and mini will fail
                package.loaded["nvim-web-devicons"] = {}
                require("mini.icons").mock_nvim_web_devicons()
                return package.loaded["nvim-web-devicons"]
            end
        end,
    },
}
