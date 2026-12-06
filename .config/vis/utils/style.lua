local M = {}

---@param style_opts VisConfig.themes.neopywal.set_style.style_opts
---@return string
function M.set_style(style_opts)
	local ret = {}
	style_opts = style_opts or {}

	for k, v in pairs(style_opts) do
		if v == "back" or v == "fore" then
			style_opts[k] = nil
		elseif type(v) == "string" and v:match("^bright_") then
			-- Assign the modified string back to the key.
			-- Note: v:sub(8) is used because "bright_" is 7 characters long.
			-- (You could also use
			style_opts[k] = v:gsub("^bright_", "")

			style_opts.bold = true
		end
	end

	for attr, val in pairs(style_opts) do
		table.insert(ret, tostring(attr) .. (type(val) == "string" and ":" .. tostring(val) or ""))
	end

	return table.concat(ret, ",")
end

return M
