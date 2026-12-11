local ReplicatedStorage = game:GetService("ReplicatedStorage")

local parentModule = require(script.Parent)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement

return function(p)
	local element = createElement(parentModule, {
		Position = UDim2.new(1, -32, 0, 16),
		AnchorPoint = Vector2.xAxis,
		Objectives = {
			{
				GoalDescription = "10 / 20 Waves Cleared!",
				Title = "Protect The Harvest!",
				Progress = 0.5
			},
			{
				GoalDescription = "1 / 20 Waves Cleared!",
				Title = "Protect The Harvest!",
				Progress = 0.05
			},
			{
				GoalDescription = "5 / 20 Waves Cleared!",
				Title = "Protect The Harvest!",
				Progress = 0.25
			},
			{
				GoalDescription = "20 / 20 Waves Cleared!",
				Title = "Protect The Harvest!",
				Progress = 1
			},
			{
				GoalDescription = "Deal 386000 Damage!",
				Title = "Deal Damage!",
				Progress = 0.9999974093264249
			}
		},
		Size = UDim2.fromOffset(300, 0)
	})

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end