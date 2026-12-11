local parent = script.Parent.Parent
local messages = require(parent.Logging.messages)

local function logWarn(p, ...)
	if messages[p] == nil then
		p = "unknownMessage"
	end

	local message = messages[p]

	warn(string.format("[Fusion] " .. message .. "\n(ID: " .. p .. ")", ...))
end

return logWarn