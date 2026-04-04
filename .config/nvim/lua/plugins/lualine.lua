return {
    "nvim-lualine/lualine.nvim",
    dependencies = { "nvim-mini/mini.icons" },
    event = "VeryLazy",
    opts = function(_, opts)
        local has_lualine, cfg = pcall(require, "custom.lualine")
        if not has_lualine then return opts end
        return cfg.setup(opts)
    end,
}
