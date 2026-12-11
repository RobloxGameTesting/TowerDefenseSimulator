local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

return function(props)
	return createElement("TextLabel", {
		BackgroundTransparency = 1,
		Position = props.Position,
		Size = props.Size,
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
		Text = props.Title,
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextSize = props.TextSize,
		TextXAlignment = Enum.TextXAlignment.Left
	}, {
		icon = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundTransparency = 1,
			Image = props.TitleIcon,
			ScaleType = Enum.ScaleType.Stretch,
			Position = UDim2.new(0, -props.Size.Y.Offset, 0.5, 0),
			Size = UDim2.fromOffset(props.Size.Y.Offset * 0.625, props.Size.Y.Offset * 0.625)
		}),
		underline = createElement("Frame", {
			Position = UDim2.new(0, -props.Size.Y.Offset, 1, 0),
			Size = UDim2.new(1, props.Size.Y.Offset, 0, 2)
		}, {
			uiGradient = createElement("UIGradient", {
				Color = ColorSequence.new(Color3.fromRGB(255, 255, 255)),
				Transparency = NumberSequence.new(0.5, 1)
			})
		})
	})
end