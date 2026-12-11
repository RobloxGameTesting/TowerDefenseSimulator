local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local useEvent = require(script.Parent.useEvent)
local useReactBinding = require(script.Parent.useReactBinding)

return function(p: string, p2)
	local v, v2 = useReactBinding(GameState.State[p] or p2)

	useEvent(GameState.Replicator:GetStateChangedSignal(p), function(p3)
		v2(p3)
	end)

	return v
end