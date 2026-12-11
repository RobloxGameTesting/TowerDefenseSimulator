local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

return function(props)
	return createElement("Frame", {
		AnchorPoint = props.anchorPoint,
		Position = props.position,
		Size = props.size or UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		Active = true,
		BackgroundColor3 = Color3.fromRGB(170, 170, 170),
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Selectable = true,
		LayoutOrder = props.layoutOrder
	}, {
		listLayout = createElement("UIListLayout", {
			Padding = UDim.new(0, 10),
			SortOrder = Enum.SortOrder.LayoutOrder,
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalAlignment = Enum.VerticalAlignment.Center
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
		padding = createElement("UIPadding", {
			PaddingTop = UDim.new(0, 3),
			PaddingBottom = UDim.new(0, 3),
			PaddingLeft = UDim.new(0, 10),
			PaddingRight = UDim.new(0, 10)
		}),
		textLabel = createElement("TextLabel", {
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			AutomaticSize = Enum.AutomaticSize.XY,
			Size = UDim2.fromScale(0, 0),
			Text = props.displayText,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = false,
			TextSize = 20,
			TextWrapped = false,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top
		}, {
			uIStroke = createElement("UIStroke", { Thickness = 2 })
		}),
		textBox = createElement("TextBox", {
			AnchorPoint = Vector2.new(1, 0.5),
			BackgroundColor3 = Color3.fromRGB(89, 89, 89),
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Position = UDim2.fromScale(0.955, 0.5),
			Size = UDim2.new(0, 50, 1, 0),
			Text = `{props.state}`,
			TextColor3 = Color3.fromRGB(223, 223, 223),
			TextScaled = false,
			TextSize = 20,
			TextWrapped = false,
			[React.Event.FocusLost] = function(p)
				local text = p.Text
				p.Text = `{props.state}`

				if props.changed then
					props.changed(text)
				end
			end
		}, {
			uIPadding1 = createElement("UIPadding", {
				PaddingBottom = UDim.new(0.15, 0),
				PaddingLeft = UDim.new(0.1, 0),
				PaddingRight = UDim.new(0.1, 0),
				PaddingTop = UDim.new(0.15, 0)
			}),
			uIStroke2 = createElement("UIStroke", {
				Color = Color3.fromRGB(56, 56, 56),
				Thickness = 2
			})
		}),
		uISizeConstraint = createElement("UISizeConstraint", { MaxSize = Vector2.new(1e999, 24) })
	})
end