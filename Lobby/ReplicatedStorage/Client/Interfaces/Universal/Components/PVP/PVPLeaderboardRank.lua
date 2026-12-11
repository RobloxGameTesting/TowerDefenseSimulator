local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.UI.Comma)
require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)
local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement
return React.memo(function(props)
	return createElement("Frame", {
		BackgroundColor3 = Color3.fromRGB(38, 38, 38),
		AnchorPoint = props.anchorPoint or Vector2.new(0.100000001, 0.5),
		Position = props.position or UDim2.fromScale(0.04, 0.5),
		Size = props.size or UDim2.fromScale(0.158, 0.158),
		SizeConstraint = props.sizeConstraint or Enum.SizeConstraint.RelativeXX
	}, {
		stroke = createElement("UIStroke", { Thickness = 2 }),
		corner = createElement("UICorner", { CornerRadius = UDim.new(0.144665, 0) }),
		text = createElement("TextLabel", {
			BackgroundTransparency = 1,
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Heavy,
				Enum.FontStyle.Normal
			),
			Size = UDim2.fromScale(1, 1),
			Text = props.text,
			TextColor3 = Color3.new(1, 1, 1),
			TextSize = 30
		}, {
			uIStroke = createElement("UIStroke", { Thickness = 5 })
		}),
		glow = createElement("ImageLabel", {
			BackgroundTransparency = 1,
			Image = "rbxassetid://96286062923748",
			ImageColor3 = props.color or Color3.fromRGB(255, 170, 0),
			Size = UDim2.fromScale(1, 1),
			ZIndex = 0
		})
	})
end)