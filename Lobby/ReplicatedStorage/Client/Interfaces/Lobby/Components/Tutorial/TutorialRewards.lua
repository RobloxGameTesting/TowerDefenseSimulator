local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Shared.UI.React)

local ReplicatedStorage2 = game:GetService("ReplicatedStorage")
local import = require(ReplicatedStorage2:WaitForChild("rbxts"):WaitForChild("RuntimeLib")).import
local script = script
local ReplicatedStorage3 = game:GetService("ReplicatedStorage")
local v = import(script, ReplicatedStorage3, "Client", "Interfaces", "Universal", "Components", "RewardItem")

return {
	TutorialRewards = function(props)
		return React.createElement(
			"Frame",
			{
				AnchorPoint = props.AnchorPoint,
				Size = props.Size,
				Position = props.Position,
				BackgroundTransparency = 1
			},
			{
				React.createElement("UIListLayout", {
					Padding = UDim.new(0, 8),
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					FillDirection = Enum.FillDirection.Horizontal
				}),
				React.createElement(v, {
					Size = UDim2.fromOffset(128, 172),
					Icon = "rbxassetid://16129597279",
					RewardText = "Demoman",
					LayoutOrder = 1
				}),
				React.createElement(v, {
					Size = UDim2.fromOffset(128, 172),
					Icon = "rbxassetid://5870325711",
					RewardText = "600 Coins",
					LayoutOrder = 2
				})
			}
		)
	end
}