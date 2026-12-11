local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local RewardItem = require(ReplicatedStorage.Client.Interfaces.Universal.Components.RewardItem)

local createElement = React.createElement

return function(props)
	local children = {}

	for _, reward in props.Rewards do
		table.insert(
			children,
			createElement(RewardItem, {
				Size = UDim2.fromOffset(128, 172),
				Icon = reward.Icon,
				RewardText = reward.Text
			})
		)
	end

	return createElement(
		"Frame",
		{
			AnchorPoint = props.AnchorPoint,
			Size = props.Size,
			Position = props.Position,
			BackgroundTransparency = 1
		},
		{
			listLayout = createElement("UIListLayout", {
				Padding = UDim.new(0, 8),
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				FillDirection = Enum.FillDirection.Horizontal
			}),
			createElement(React.Fragment, {}, children)
		}
	)
end