local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local RewardPlayerTeam = require(script.Parent.RewardPlayerTeam)

local createElement = React.createElement

local function RewardTowersBanner(p)
	local children = {}

	for k, player in p.players do
		children[k] = createElement(RewardPlayerTeam, {
			team = p.team,
			player = player,
			LayoutOrder = k,
			ZIndex = k,
			Visible = true
		})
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