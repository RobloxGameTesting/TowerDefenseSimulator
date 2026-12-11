local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local symbol = luaupolyfill.Symbol

require(script.Parent:WaitForChild("types"))

local for_ = symbol.for_("$$jest-matchers-object")

local function getState()
	return _G[for_].state
end

return { JEST_MATCHERS_OBJECT = for_, getState = getState }