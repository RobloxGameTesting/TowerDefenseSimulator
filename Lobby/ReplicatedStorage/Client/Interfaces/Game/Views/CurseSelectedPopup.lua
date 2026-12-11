local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CurseVotedFor = require(ReplicatedStorage.Client.Interfaces.Game.Components.CurseVotedFor)
local React = require(ReplicatedStorage.Shared.UI.React)
local useGameStateValue = require(ReplicatedStorage.Client.Interfaces.Hooks.useGameStateValue)
local useReplicatedState = require(ReplicatedStorage.Client.Interfaces.Hooks.useReplicatedState)
local useTagReplicators = require(ReplicatedStorage.Client.Interfaces.Hooks.useTagReplicators)

local createElement = React.createElement

local function render()
	local v = useTagReplicators("CurseReplicator")[1]

	local modifier = useReplicatedState(v, "VotedWon")
	local v2 = useReplicatedState(v, "Index")

	if useGameStateValue("GameStarted") and modifier ~= nil then
		return createElement(CurseVotedFor, { enabled = true, index = v2, modifier = modifier })
	end
end

return function(props)
	props.setDisplayOrder(999999999)
	props.setIgnoreGuiInset(true)
	props.setZIndexBehavior(Enum.ZIndexBehavior.Global)

	return createElement(render)
end