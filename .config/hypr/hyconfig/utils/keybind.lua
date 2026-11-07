local M = {}
local Notify = require("hyconfig.utils.notify")

---@param bind_table Hyconfig.utils.keybinds.layout_bind.bind_table
function M.layout_bind(bind_table)
    return function()
        local workspace = hl.get_active_special_workspace()
            or hl.get_active_workspace()

        if not workspace then return end
        local layout = workspace.tiled_layout
        if type(bind_table[layout]) == "function" then
            bind_table[layout]()
        else
            hl.dispatch(bind_table[layout])
        end
    end
end

---@param keys string|string[]
---@return string
function M.format_keybind(keys)
    if type(keys) == "string" then return keys end
    if type(keys) == "function" then keys = keys() end

    assert(type(keys) == "table", "Expected table for keybind argument.")
    return table.concat(keys, " + ")
end

---@param config Hyconfig.utils.keybind.set_keybind.config
function M.set_keybind(config)
    local opts = config.opts or {}
    if type(config.dispatch) == "string" then
        hl.bind(
            config.bind,
            hl.dsp.exec_cmd(config.dispatch --[[@as string]]),
            opts
        )
    else
        hl.bind(config.bind, config.dispatch --[[@as HL.Dispatcher]], opts)
    end
end

---@param config Hyconfig.utils.keybind.set_submap.config
function M.set_submap(config)
    assert(config.submaps ~= nil, "Missing submapping configuration.")
    assert(
        type(config.name) == "string",
        "Missing submapping name." .. config.name .. "."
    )

    hl.bind(config.activation_bind, function()
        Notify.send({
            msg = "Entered `"
                .. config.name
                .. "` mode,\\npress escape to exit.",
        })
        hl.dispatch(hl.dsp.submap(config.name))
    end)

    hl.define_submap(config.name, function()
        hl.bind("escape", function()
            Notify.send({ msg = "Exitted `" .. config.name .. "` mode." })
            hl.dispatch(hl.dsp.submap("reset"))
        end)

        for _, submaps in pairs(config.submaps) do
            local submap = submaps[1]
            assert(
                string.lower(submap) ~= "escape",
                "Can't set submapping key to 'Escape'."
            )

            local dispatch = submaps[2]
            local opts = submaps.opts or {}

            if type(dispatch) ~= "string" then
                hl.bind(submap, dispatch --[[@as HL.Dispatcher]], opts)
                goto continue
            end

            hl.bind(submap, function()
                hl.dispatch(hl.dsp.submap("reset"))
                hl.dispatch(hl.dsp.exec_cmd("" .. dispatch))
            end, opts)

            ::continue::
        end
    end)
end

return M
