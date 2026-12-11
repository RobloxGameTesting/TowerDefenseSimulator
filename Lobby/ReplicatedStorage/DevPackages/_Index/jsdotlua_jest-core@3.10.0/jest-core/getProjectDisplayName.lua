local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local boolean = luaupolyfill.Boolean

require(script.Parent.Parent:WaitForChild("jest-types"))

local function getProjectDisplayName(p)
	local name

	if typeof(p.displayName) == "table" then
		name = p.displayName.name
	end

	return boolean.toJSBoolean(name) and name or nil
end

return { default = getProjectDisplayName }