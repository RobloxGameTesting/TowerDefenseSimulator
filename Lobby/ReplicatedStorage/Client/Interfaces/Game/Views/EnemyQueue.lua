local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EnemyQueue = require(ReplicatedStorage.Client.Interfaces.Game.Components.PVP.EnemyQueue)
local useGameStateValue = require(ReplicatedStorage.Client.Interfaces.Hooks.useGameStateValue)

local useScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useScale)

local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

return function()
	local v = useGameStateValue("GameMode", "")
	local scale = useScale(1.5)

	if v == "PVP" then
		return createElement(
			"Frame",
			{
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.fromScale(0.5, 0),
				Size = UDim2.fromOffset(640, 60)
			},
			{
				uiScale = createElement("UIScale", { Scale = scale }),
				enemyQueue = createElement(EnemyQueue)
			}
		)
	end
end