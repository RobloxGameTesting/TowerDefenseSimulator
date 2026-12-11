local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

return function(props)
	local v = {
		UIListLayout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0.03, 0)
		})
	}

	for _, siz in props.sizes do
		local formatted = `Size_{siz}`
		local backgroundColor

		if props.selected == siz then
			backgroundColor = Color3.fromRGB(0, 255, 150)
		else
			backgroundColor = Color3.fromRGB(90, 90, 90)
		end

		v[formatted] = createElement("ImageButton", {
			BackgroundColor3 = backgroundColor,
			BorderSizePixel = 0,
			LayoutOrder = siz,
			Size = UDim2.fromScale(0.24, 0.8),
			[React.Event.Activated] = function()
				props.onSelect(siz)
			end
		}, {
			UIAspectRatioConstraint = createElement("UIAspectRatioConstraint", { AspectRatio = 1 }),
			UICorner = createElement("UICorner", { CornerRadius = UDim.new(0.15, 0) }),
			UIStroke = createElement("UIStroke", {
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
				Thickness = 0.075,
				Color = props.selected == siz and Color3.fromRGB(0, 187, 109) or Color3.fromRGB(75, 75, 75)
			}),
			Label = createElement("TextLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(0.8, 0.8),
				FontFace = Font.fromName("Montserrat", Enum.FontWeight.Heavy),
				Text = tostring(siz),
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true
			}, {
				UIStroke = createElement("UIStroke", {
					StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
					Thickness = 0.05
				})
			})
		})
	end

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.27, 0.595),
		Size = UDim2.fromScale(0.3, 0.16)
	}, {
		PartySizeLabel = createElement("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 1),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.42),
			Size = UDim2.fromScale(1, 0.42),
			FontFace = Font.fromName("Montserrat", Enum.FontWeight.Heavy),
			Text = "Party Size:",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true
		}, {
			UIStroke = createElement("UIStroke", { Thickness = 2 })
		}),
		SizeList = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 1),
			Size = UDim2.fromScale(1, 0.5)
		}, v)
	})
end