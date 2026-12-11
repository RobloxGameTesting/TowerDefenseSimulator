local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameModeCard = require(script.Parent.GameModeCard)
local GameModeData = require(ReplicatedStorage.Shared.Data.GameModeData)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

return function(p)
	local root = ReactRoblox.createRoot(p)
	root:render(React.createElement(
		"Frame",
		{
			Size = UDim2.fromScale(0.25, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1
		},
		{
			aspectRatio = React.createElement("UIAspectRatioConstraint", { AspectRatio = 0.55 }),
			uiListLayout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				SortOrder = Enum.SortOrder.Name,
				Padding = UDim.new(0.1, 0)
			}),
			card1 = React.createElement(GameModeCard, {
				title = "Fallen",
				subTitle = "For the experienced user",
				subTitleColor = Color3.fromRGB(160, 82, 255),
				character = 76374497500215,
				background = 136297780799266,
				hideOnPrevious = true,
				rewardInfo = GameModeData.Casual
			}, {})
		}
	))

	return function()
		root:unmount()
	end
end