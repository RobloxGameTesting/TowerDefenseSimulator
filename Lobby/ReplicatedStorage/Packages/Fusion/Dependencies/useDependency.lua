local parent = script.Parent.Parent
require(parent.PubTypes)
local sharedState = require(parent.Dependencies.sharedState)

local initialisedStack = sharedState.initialisedStack

local function useDependency(p)
	local dependencySet = sharedState.dependencySet

	if dependencySet ~= nil then
		local initialisedStackSize = sharedState.initialisedStackSize

		if initialisedStackSize > 0 and initialisedStack[initialisedStackSize][p] ~= nil then
			return
		end

		dependencySet[p] = true
	end
end

return useDependency