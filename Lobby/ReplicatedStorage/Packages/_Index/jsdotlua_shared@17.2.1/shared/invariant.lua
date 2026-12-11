local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local err = luaupolyfill.Error

local function invariant(p, formatString, ...)
	if not p then
		error(err(string.format(formatString, ...)))
	end
end

return invariant