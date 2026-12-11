local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement

return (React.memo(function(props)
	local radius = props.Radius
	local showOnlyBoundary = props.ShowOnlyBoundary or false
	local v = showOnlyBoundary and 2 or 1
	local mapped = radius:map(function(p)
		return UDim2.fromOffset(p * 32 * v, p * 32 * v)
	end)
	local color

	if showOnlyBoundary then
		color = Color3.fromRGB(255, 52, 52)
	else
		color = props.Color
	end

	return createElement("SurfaceGui", {
		Brightness = 2,
		PixelsPerStud = 32,
		SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
		Face = Enum.NormalId.Top,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Enabled = radius:map(function(p): boolean
			return p > 0
		end)
	}, {
		canvasGroup = createElement(
			"CanvasGroup",
			{
				GroupTransparency = 0.8,
				BackgroundColor3 = color,
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1)
			},
			{
				bounding = createElement("ImageLabel", {
					Image = "rbxassetid://300134974",
					ImageTransparency = showOnlyBoundary and 1 or 0,
					ImageColor3 = color,
					ScaleType = Enum.ScaleType.Tile,
					SliceCenter = Rect.new(0, 256, 0, 256),
					TileSize = UDim2.fromOffset(30, 30),
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = color,
					BackgroundTransparency = showOnlyBoundary and 0 or 1,
					Position = UDim2.fromScale(0.5, 0.5),
					Size = mapped,
					ZIndex = 5
				}, {
					uICorner = createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
					uiStroke = createElement("UIStroke", {
						Thickness = 1,
						Color = Color3.fromRGB(255, 107, 107),
						Enabled = showOnlyBoundary
					})
				})
			}
		),
		bounding1 = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = color,
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = mapped,
			ZIndex = 5
		}, {
			uIStroke = createElement("UIStroke", { Color = color, Thickness = 2 }),
			uICorner3 = createElement("UICorner", { CornerRadius = UDim.new(1, 0) })
		})
	})
end, function(data, data2): boolean
	return data.Radius == data2.Radius and data.Color == data2.Color and data.ShowOnlyBoundary == data2.ShowOnlyBoundary
end))