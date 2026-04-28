local has_icons, icons = pcall(require, "config.icons")
if not has_icons then return {} end
icons = icons.get("mason")
return {
    "mason-org/mason.nvim",
    opts = {
        ui = {
            icons = {
                package_installed = icons.installed,
                package_pending = icons.pending,
                package_uninstalled = icons.uninstalled,
            },
        },
    },
}
