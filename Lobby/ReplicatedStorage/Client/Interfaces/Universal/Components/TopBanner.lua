local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

return function(props)
	local children = {}

	if not props.RemoveGradient then
		children.uiGradient = createElement("UIGradient", {
			Color = ColorSequence.new(Color3.fromRGB(255, 255, 255)),
			Rotation = -90,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.719),
				NumberSequenceKeypoint.new(0.279, 0.781),
				NumberSequenceKeypoint.new(1, 1)
			})
		})
	end

	children["header-title"] = createElement("TextLabel", {
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(24, 40),
		Size = UDim2.new(0.35, 0, 0, 14),
		FontFace = Font.fromEnum(Enum.Font.Gotham),
		Text = props.SmallTitle,
		TextScaled = true,
		TextColor3 = Color3.fromRGB(167, 167, 167),
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left
	}, {
		uiAspectRatioConstraint = createElement("UIAspectRatioConstraint", {
			AspectRatio = 9.789,
			AspectType = Enum.AspectType.FitWithinMaxSize,
			DominantAxis = Enum.DominantAxis.Width
		})
	})

	children.title = createElement("TextLabel", {
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(24, 64),
		Size = UDim2.new(1, 0, 0, 25),
		FontFace = Font.fromEnum(Enum.Font.GothamBold),
		Text = props.Title,
		TextScaled = true,
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left
	}, {
		stroke = createElement("UIStroke", { Thickness = 2, Color = Color3.fromRGB(0, 0, 0) })
	})

	if props.children then
		for _, child in props.children do
			table.insert(children, child)
		end
	end

	return createElement("Frame", {
		Size = props.Size,
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BorderSizePixel = 0,
		BackgroundTransparency = props.BackgroundTransparency or 0,
		LayoutOrder = props.LayoutOrder
	}, children)
end