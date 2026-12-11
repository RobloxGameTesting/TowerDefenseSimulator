local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement
return (React.memo(function(_)
	return createElement(
		"Frame",
		{
			BackgroundColor3 = Color3.new(1, 1, 1),
			Size = UDim2.fromScale(0.204606, 0.099864)
		},
		{
			uIGradient = createElement("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.new()),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(54, 54, 54))
				}),
				Rotation = 90
			}),
			uICorner = createElement("UICorner", { CornerRadius = UDim.new(0.106667, 0) }),
			uIStroke = createElement("UIStroke", {
				Color = Color3.new(1, 1, 1),
				Thickness = 2,
				Transparency = 0.8
			}),
			chanceRate = createElement("TextLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Bold,
					Enum.FontStyle.Normal
				),
				Position = UDim2.fromScale(0.5, 0.95),
				Size = UDim2.fromScale(0.7, 0.4),
				Text = "0.00%",
				TextColor3 = Color3.new(1, 1, 1),
				TextScaled = true,
				ZIndex = 2
			}, {
				uIStroke = createElement("UIStroke", { Thickness = 2 })
			}),
			uIAspectRatioConstraint = createElement("UIAspectRatioConstraint", {
				AspectRatio = 0.93
			})
		}
	)
end))