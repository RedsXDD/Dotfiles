return {
    "stevearc/conform.nvim",
    opts = {
        formatters = { shfmt = { prepend_args = { "--case-indent" } } },
        formatters_by_ft = {
            xml = { "xmlformatter" },
            svg = { "xmlformatter" },
        },
    },
}
