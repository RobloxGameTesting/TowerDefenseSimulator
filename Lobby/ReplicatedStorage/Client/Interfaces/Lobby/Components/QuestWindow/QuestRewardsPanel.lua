local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local RewardList = require(script.Parent.RewardList)

local createElement = React.createElement

local function textSizeConstraint(maxTextSize: number, value: number?) -- 1 equivalent call inferred from this helper
	return createElement("UITextSizeConstraint", {
		MaxTextSize = maxTextSize,
		MinTextSize = value or 8
	})
end

return function(props)
	return createElement(React.Fragment, {}, {
		Divider = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BorderSizePixel = 0,
			Position = UDim2.new(0.75, 0, 0.43, 0),
			Size = UDim2.new(0.36, 0, 0.005, 0)
		}, {
			Gradient = createElement("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0))
				})
			})
		}),
		RewardsTitle = createElement("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Position = UDim2.new(0.75, 0, 0.385, 0),
			Size = UDim2.new(0.34, 0, 0.045, 0),
			Text = props.Title,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextSize = 20,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Center
		}, { TextSizeConstraint = textSizeConstraint(20) }), -- inferred equivalent call
		Rewards = createElement(RewardList, {
			CellPadding = UDim2.fromOffset(8, 0),
			CellSize = UDim2.new(0.225, 0, 0.92, 0),
			FillDirectionMaxCells = 4,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			IsMobile = props.IsMobile,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.75, 0, 0.525, 0),
			Rewards = props.Rewards,
			ShowQuantity = true,
			Size = UDim2.new(0.36, 0, 0.24, 0),
			TooltipKeyPrefix = props.TooltipKeyPrefix
		})
	})
end