local parent = script.Parent.Parent
require(parent.PubTypes)
local sharedState = require(parent.Dependencies.sharedState)

local initialisedStack = sharedState.initialisedStack

local function initDependency(p)
	local initialisedStackSize = sharedState.initialisedStackSize

	for i, v in ipairs(initialisedStack) do
		if initialisedStackSize < i then
			break
		end

		v[p] = true
	end
end

return initDependency