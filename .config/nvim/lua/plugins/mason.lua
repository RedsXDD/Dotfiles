return {
    "mason-org/mason.nvim",
    opts = {
        ui = {
            icons = {
                package_installed = ConfigUtils.icons.mason.installed,
                package_pending = ConfigUtils.icons.mason.pending,
                package_uninstalled = ConfigUtils.icons.mason.uninstalled,
            },
        },
    },
}
