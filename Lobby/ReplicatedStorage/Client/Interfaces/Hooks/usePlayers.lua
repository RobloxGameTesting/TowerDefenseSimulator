local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Shared.UI.React)

local useEvent = require(ReplicatedStorage.Client.Interfaces.Hooks.useEvent)

return function()
	local state, setState = React.useState(Players:GetPlayers())

	useEvent(Players.PlayerAdded, function(_)
		setState(Players:GetPlayers())
	end, {})

	useEvent(Players.PlayerRemoving, function(_)
		setState(Players:GetPlayers())
	end, {})

	return state
end