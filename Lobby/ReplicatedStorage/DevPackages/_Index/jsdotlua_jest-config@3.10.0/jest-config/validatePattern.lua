local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local boolean = luaupolyfill.Boolean
local luauregexp = require(script.Parent.Parent:WaitForChild("luau-regexp"))

local function validatePattern(p: string?): boolean
	if p == nil or not boolean.toJSBoolean(p) or pcall(function()
		luauregexp(p, "i")
	end) then
		return true
	end

	return false
end

return { default = validatePattern }