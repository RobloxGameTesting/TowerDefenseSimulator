local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

return function(props)
	return createElement("TextButton", {
		Position = props.position,
		AnchorPoint = props.anchorPoint,
		Size = props.size or UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = Color3.fromRGB(170, 170, 170),
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json"),
		Text = "",
		TextColor3 = Color3.fromRGB(0, 0, 0),
		TextSize = 14,
		LayoutOrder = props.layoutOrder,
		[React.Event.Activated] = function()
			if props.clicked then
				props.clicked()
			end
		end
	}, {
		textLabel = createElement("TextLabel", {
			AnchorPoint = Vector2.new(0, 0),
			Position = UDim2.fromScale(0, 0),
			Size = UDim2.fromScale(0, 1),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Text = props.displayText,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 20,
			TextWrapped = true
		}, {
			uIStroke = createElement("UIStroke", { Thickness = 2 }),
			uIPadding = createElement("UIPadding", {
				PaddingLeft = UDim.new(0, 10),
				PaddingRight = UDim.new(0, 10),
				PaddingTop = UDim.new(0, 4),
				PaddingBottom = UDim.new(0, 2)
			})
		}),
		uICorner = createElement("UICorner", { CornerRadius = UDim.new(0, 4) }),
		uIStroke1 = createElement(
			"UIStroke",
			{
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Color = Color3.fromRGB(255, 255, 255),
				Thickness = 2
			},
			{
				uIGradient = createElement("UIGradient", {
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromRGB(58, 58, 58)),
						ColorSequenceKeypoint.new(1, Color3.fromRGB(209, 209, 209))
					}),
					Rotation = -90
				})
			}
		),
		uISizeConstraint = createElement("UISizeConstraint", { MaxSize = Vector2.new(1e999, 24) })
	})
end