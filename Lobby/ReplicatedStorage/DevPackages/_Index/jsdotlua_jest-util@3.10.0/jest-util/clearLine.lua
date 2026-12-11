local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local boolean = luaupolyfill.Boolean
require(script.Parent.Parent:WaitForChild("jest-roblox-shared"))

local function clearLine(object)
	if boolean.toJSBoolean(object.isTTY) then
		object:write("\27[999D\27[K")
	end
end

return { default = clearLine }