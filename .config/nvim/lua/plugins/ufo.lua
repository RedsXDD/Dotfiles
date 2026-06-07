return {
    "kevinhwang91/nvim-ufo",
    dependencies = "kevinhwang91/promise-async",
    event = "VeryLazy",
    keys = {
        { "zr", function() require("ufo").openFoldsExceptKinds() end },
        { "zm", function() require("ufo").closeFoldsWith() end },
        { "zR", function() require("ufo").openAllFolds() end },
        { "zM", function() require("ufo").closeAllFolds() end },
        { "]z", desc = "Next closed fold", function() require("ufo").goNextClosedFold() end },
        { "[z", desc = "Previous closed fold", function() require("ufo").goPreviousClosedFold() end },
    },
    opts = function(_, lazyvim_opts)
        local has_icons, icons = pcall(require, "config.icons")
        if not has_icons then return lazyvim_opts end
        icons = icons.get("misc")

        local opts = {
            provider_selector = function() return { "treesitter", "indent" } end,
            preview = {
                win_config = {
                    border = icons.float_border,
                    scrollU = "<C-u>",
                    scrollD = "<C-d>",
                    jumpTop = "[",
                    jumpBot = "]",
                },
            },
        }

        return opts
    end,
}
