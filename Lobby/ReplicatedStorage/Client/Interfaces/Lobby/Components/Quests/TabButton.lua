local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

return function(props)
	return createElement("TextButton", {
		Text = "",
		AnchorPoint = props.AnchorPoint or Vector2.new(0, 0.5),
		BackgroundColor3 = Color3.fromRGB(166, 146, 172),
		ClipsDescendants = true,
		Position = props.Position or UDim2.fromScale(0, 0.5),
		Selectable = true,
		Size = props.Size or UDim2.new(0, 200, 1, 0),
		LayoutOrder = props.LayoutOrder,
		SizeConstraint = props.SizeConstraint,
		[React.Event.Activated] = props.OnActivated
	}, {
		icon = createElement("ImageLabel", {
			Image = props.Icon,
			ScaleType = Enum.ScaleType.Fit,
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.fromScale(0.12, 1.167),
			Size = UDim2.fromScale(1.333, 1.333),
			SizeConstraint = Enum.SizeConstraint.RelativeYY,
			ZIndex = 0
		}),
		amount = createElement("TextLabel", {
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Heavy,
				Enum.FontStyle.Normal
			),
			Text = props.Title,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 24,
			TextScaled = true,
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.fromScale(1, 1)
		}, {
			createElement("UIStroke", { Thickness = 2, Transparency = 0.5 }),
			createElement("UIPadding", {
				PaddingBottom = UDim.new(0.2, 0),
				PaddingTop = UDim.new(0.2, 0)
			})
		}),
		createElement("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = Color3.fromRGB(255, 255, 255),
			Thickness = 2
		}),
		createElement("UICorner", { CornerRadius = UDim.new(0.125, 0) })
	})
end