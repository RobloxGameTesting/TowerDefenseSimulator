local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

return function(props)
	return createElement("Frame", {
		AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(22, 22, 22),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		LayoutOrder = props.LayoutOrder,
		Position = props.Position,
		Size = props.Size,
		ZIndex = props.ZIndex
	}, {
		InnerBar = createElement("Frame", {
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BorderSizePixel = 0,
			Size = UDim2.new(math.clamp(props.Progress or 0, 0, 1), 0, 1, 0),
			ZIndex = props.ZIndex
		}, {
			Gradient = createElement("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 124, 0)),
					ColorSequenceKeypoint.new(0.3633, Color3.fromRGB(255, 165, 11)),
					ColorSequenceKeypoint.new(0.7422, Color3.fromRGB(255, 207, 22)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255))
				})
			}),
			Corner = createElement("UICorner", { CornerRadius = UDim.new(0, 100) })
		}),
		Corner = createElement("UICorner", { CornerRadius = UDim.new(0, 100) })
	})
end