local parent = script.Parent.Parent
local logError = require(parent.Logging.logError)

local function restrictRead(p: string, p2)
	local v = getmetatable(p2)

	if v == nil then
		v = {}
		setmetatable(p2, v)
	end

	function v.__index(_, p3)
		logError("strictReadError", nil, tostring(p3), p)
	end

	return p2
end

return restrictRead