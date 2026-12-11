local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local RewardIcon = require(script.Parent.RewardIcon)

local useTransparencyModifier = require(ReplicatedStorage.Client.Interfaces.Hooks.useTransparencyModifier)

local createElement = React.createElement

local function RewardRewardsSection(state)
	state.rewards = state.rewards or {}
	local children = {}

	for k, reward in state.rewards do
		reward.index = k
		children[k] = createElement(RewardIcon, reward)
	end

	local v = useTransparencyModifier(state.transparency)

	return createElement("ScrollingFrame", {
		Active = true,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.fromRGB(9, 9, 9),
		BackgroundTransparency = v(0),
		BorderColor3 = Color3.new(),
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(),
		Position = UDim2.fromScale(0.0197133, 0.392982),
		ScrollBarImageColor3 = Color3.new(),
		ScrollBarThickness = 6,
		Size = UDim2.fromScale(0.549283, 0.566667)
	}, {
		uIListLayout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			Padding = UDim.new(0, 20),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Wraps = true
		}),
		uIPadding = createElement("UIPadding", {
			PaddingBottom = UDim.new(0, 15),
			PaddingLeft = UDim.new(0, 15),
			PaddingRight = UDim.new(0, 15),
			PaddingTop = UDim.new(0, 15)
		}),
		uIStroke = createElement("UIStroke", {
			Color = Color3.new(1, 1, 1),
			Thickness = 2,
			Transparency = v(0.8)
		}),
		uICorner = createElement("UICorner", { CornerRadius = UDim.new(0.0137694, 0) })
	}, children)
end

return React.memo(RewardRewardsSection)