local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CircularRangeRing = require(ReplicatedStorage.Client.Interfaces.Game.Components.NewTowerRange.CircularRangeRing)

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement
local useReplicatorBinding = require(ReplicatedStorage.Client.Interfaces.Hooks.useReplicatorBinding)

local useTagReplicatorInstance = require(ReplicatedStorage.Client.Interfaces.Hooks.useTagReplicatorInstance)
local memo = React.memo

local color = Color3.fromRGB(114, 179, 223)

return {
	HideDefaultRing = true,
	Render = memo(function(p)
		local radius = useReplicatorBinding(
			useTagReplicatorInstance(p.Model, "TowerReplicator", "Tower"),
			"PatrolRange",
			16
		)

		return createElement(CircularRangeRing, {
			target = p.Model:FindFirstChild("PatrolPos"),
			radius = radius,
			color = color,
			alwaysOnTop = true
		})
	end)
}