local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

return function(props)
	return createElement(
		"Frame",
		{
			BackgroundTransparency = 1,
			Size = props.Size,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5)
		},
		{
			uistroke = createElement("UIStroke", {
				ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
				Color = props.OutlineColor or Color3.fromRGB(255, 255, 255),
				Thickness = props.OutlineThickness or 1
			}),
			uicorner = createElement("UICorner", {
				CornerRadius = props.CornerRadius or UDim.new(0, 10)
			})
		}
	)
end