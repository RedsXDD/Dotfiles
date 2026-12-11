return {
    "stevearc/conform.nvim",
    opts = {
        formatters = { shfmt = { prepend_args = { "--case-indent" } } },
        formatters_by_ft = {
            kdl = { "kdlfmt" },
            xml = { "xmlformatter" },
            svg = { "xmlformatter" },
        },
    },
}
