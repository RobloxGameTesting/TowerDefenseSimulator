local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local React = require(ReplicatedStorage.Shared.UI.React)
local useEvent = require(script.Parent.useEvent)

local useState = React.useState
local useBinding = React.useBinding

local v = workspace.Type.Value == "Game"

return function(p: string, p2, flag: boolean?)
	local v2 = flag and useBinding or useState

	if not v then
		local v3, _ = v2(p2)

		return v3
	end

	local v3 = GameState[p]

	if v3 ~= nil then
		p2 = v3
	end

	local v4, v5 = v2(p2)

	useEvent(GameState.Replicator:GetStateChangedSignal(p), function(p3)
		v5(p3)
	end)

	return v4
end