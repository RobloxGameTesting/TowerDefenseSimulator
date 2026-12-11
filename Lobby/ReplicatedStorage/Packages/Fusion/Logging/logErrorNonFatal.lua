local parent = script.Parent.Parent
require(parent.Types)
local messages = require(parent.Logging.messages)

local function logErrorNonFatal(p: string, p2, ...)
	if messages[p] == nil then
		p = "unknownMessage"
	end

	local message = messages[p]
	local v

	if p2 == nil then
		v = string.format("[Fusion] " .. message .. "\n(ID: " .. p .. ")", ...)
	else
		local v2 = message:gsub("ERROR_MESSAGE", p2.message)
		v = string.format("[Fusion] " .. v2 .. "\n(ID: " .. p .. ")\n---- Stack trace ----\n" .. p2.trace, ...)
	end

	task.spawn(function(...)
		error(v:gsub("\n", "\n    "), 0)
	end, ...)
end

return logErrorNonFatal