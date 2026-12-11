local parent = script.Parent.Parent
require(parent.PubTypes)
local parseError = require(parent.Logging.parseError)
local sharedState = require(parent.Dependencies.sharedState)

local initialisedStack = sharedState.initialisedStack
local v = 0

local function captureDependencies(dependencySet, callback, ...)
	local dependencySet2 = sharedState.dependencySet
	sharedState.dependencySet = dependencySet

	sharedState.initialisedStackSize += 1
	local initialisedStackSize = sharedState.initialisedStackSize

	if v < initialisedStackSize then
		initialisedStack[initialisedStackSize] = {}
		v = initialisedStackSize
	else
		table.clear(initialisedStack[initialisedStackSize])
	end

	local v2 = table.pack(xpcall(callback, parseError, ...))

	sharedState.dependencySet = dependencySet2
	sharedState.initialisedStackSize -= 1

	return table.unpack(v2, 1, v2.n)
end

return captureDependencies