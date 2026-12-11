local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local Button = require(script.Parent.Button)

local createElement = React.createElement

local function EmptyCrates(p)
	return createElement(
		"Frame",
		{
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.54),
			Size = UDim2.fromScale(0.8, 0.3)
		},
		{
			Layout = createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				Padding = UDim.new(0.04, 0),
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center
			}),
			Message = createElement("TextLabel", {
				BackgroundTransparency = 1,
				FontFace = Font.fromName("Montserrat", Enum.FontWeight.ExtraBold, Enum.FontStyle.Normal),
				LayoutOrder = 1,
				Size = UDim2.fromScale(1, 0.28),
				Text = "You have no crates!",
				TextColor3 = Color3.new(1, 1, 1),
				TextScaled = true
			}, {
				SizeConstraint = createElement("UITextSizeConstraint", {
					MaxTextSize = 32,
					MinTextSize = 18
				}),
				Stroke = createElement("UIStroke", { Thickness = 2, Transparency = 0.5 })
			}),
			GoToShop = createElement(Button, {
				color = Color3.fromRGB(0, 217, 255),
				dontScale = true,
				dontUseRatio = true,
				layoutOrder = 2,
				onClick = p.onGoToShop,
				size = UDim2.fromOffset(200, 54),
				text = "Go to Shop",
				textSize = 18
			})
		}
	)
end

return React.memo(EmptyCrates)