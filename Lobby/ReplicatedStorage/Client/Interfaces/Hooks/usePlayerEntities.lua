local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Shared.UI.React)

local PlayerReplicator = require(ReplicatedStorage.Client.Modules.Replicators.PlayerReplicator)

local useEvent = require(ReplicatedStorage.Client.Interfaces.Hooks.useEvent)

return function()
	local state, setState = React.useState(function()
		return PlayerReplicator.GetPlayers()
	end)

	useEvent(PlayerReplicator.PlayerAdded, function(_)
		setState(Players:GetPlayers())
	end, {})

	useEvent(PlayerReplicator.PlayerRemoving, function(_)
		setState(Players:GetPlayers())
	end, {})

	return state
end