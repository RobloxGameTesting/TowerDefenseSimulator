local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Client.Interfaces.Components.Player)
local React = require(ReplicatedStorage.Shared.UI.React)
local TowerPreview = require(ReplicatedStorage.Client.Interfaces.Components.Previews.TowerPreview)

local createElement = React.createElement

local function RewardTowersBanner(p)
	local v = {}

	for k, tower in p.towers do
		table.insert(v, { tower = k, skin = tower })
	end

	local children = {}

	for i = 1, #v do
		children[i] = createElement(
			"Frame",
			{
				BackgroundColor3 = Color3.new(),
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(3, 3)
			},
			{
				towerModel = createElement(TowerPreview, {
					tower = v[i].tower,
					skin = v[i].skin,
					level = 0,
					flat = false,
					preview = false,
					animate = true,
					icon = false,
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromScale(2, 2),
					pause = false,
					shadow = false
				}),
				uIAspectRatioConstraint = createElement("UIAspectRatioConstraint")
			}
		)
	end

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundTransparency = 1,
		Position = UDim2.new(0.5, 0, -0.35, 0),
		Size = UDim2.fromScale(1, 0.175276),
		ZIndex = -1
	}, {
		uIListLayout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0, -70),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center
		}),
		towers = createElement(React.Fragment, nil, children)
	})
end

return React.memo(RewardTowersBanner)