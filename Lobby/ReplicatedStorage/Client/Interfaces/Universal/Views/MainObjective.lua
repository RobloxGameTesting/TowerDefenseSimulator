local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Components = ReplicatedStorage.Client.Interfaces.Game.Components
local Hooks = ReplicatedStorage.Client.Interfaces.Hooks

local React = require(ReplicatedStorage.Shared.UI.React)

local useGameStateValue = require(Hooks.useGameStateValue)
local useReplicatedState = require(Hooks.useReplicatedState)
local useTagReplicators = require(Hooks.useTagReplicators)
local useViewEnabled = require(Hooks.useViewEnabled)

local MainObjective = require(Components.MainObjective)

local createElement = React.createElement

return function(_)
	local v = useViewEnabled("Hotbar")
	local visible = useViewEnabled("Upgrades")
	local v2 = useViewEnabled("")

	local v3 = useGameStateValue("Objective", {}) or {}
	local v4 = useGameStateValue("GameStarted", false)
	local v5 = useGameStateValue("GameOver", false)

	local v6 = useReplicatedState(useTagReplicators("VoteManager")[1], "Enabled")

	local name = v3.name
	local icon = v3.icon
	local progress = v3.progress
	local completed = v3.completed
	local subText = v3.subText

	if not v4 or v5 then
		return
	end

	if v or v2 or visible then
		visible = v6 ~= true
	end

	return createElement("Frame", {
		Visible = visible,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1
	}, {
		objective = createElement(MainObjective, {
			Visible = name ~= nil,
			title = name,
			icon = icon,
			collectText = progress,
			subText = subText,
			completed = completed
		})
	})
end