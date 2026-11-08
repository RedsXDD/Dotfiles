return {
    "mason-org/mason.nvim",
    opts = {
        ui = {
            icons = {
                package_installed = I.mason.installed,
                package_pending = I.mason.pending,
                package_uninstalled = I.mason.uninstalled,
            },
        },
    },
}
