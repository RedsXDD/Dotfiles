local M = {}
local Notify = require("hyconfig.utils.notify")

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
        hl.bind(config.bind, hl.dsp.exec_cmd(config.dispatch), opts)
    else
        hl.bind(config.bind, config.dispatch --[[@as HL.Dispatcher]], opts)
    end
end

---@param config Hyconfig.utils.keybind.set_submap.config
function M.set_submap(config)
    assert(
        type(config.name) == "string",
        "Missing submapping name." .. config.name .. "."
    )

    assert(config.submaps ~= nil, "Missing submapping configuration.")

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
