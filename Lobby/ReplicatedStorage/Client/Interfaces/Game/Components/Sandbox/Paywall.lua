local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)
local createElement = React.createElement

return function()
	return createElement("Frame", {
		Size = UDim2.fromScale(1, 1),
		ZIndex = 999,
		BackgroundTransparency = 0.4,
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Visible = true
	}, {
		uICorner = createElement("UICorner"),
		content = createElement(
			"Frame",
			{
				Size = UDim2.fromScale(0.48, 0.36),
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5)
			},
			{
				list = createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, 10)
				}),
				image = createElement("ImageLabel", {
					Image = "rbxassetid://1197061307",
					ScaleType = Enum.ScaleType.Fit,
					Size = UDim2.fromScale(0.7, 0.7),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					LayoutOrder = 0,
					BackgroundTransparency = 1,
					ZIndex = 999
				}, {
					ratio = createElement("UIAspectRatioConstraint", { AspectRatio = 1 })
				}),
				text = createElement(TextLabel, {
					Size = UDim2.new(0.8, 0, 0.7, 0),
					Position = UDim2.new(0.5, 0, 0, 10),
					AnchorPoint = Vector2.new(0.5, 0),
					LayoutOrder = 1,
					Text = "Unlock this feature with the Admin mode gamepass!",
					FontWeight = "ExtraBold",
					StrokeColor = Color3.fromRGB(0, 0, 0),
					StrokeThickness = 4
				})
			}
		)
	})
end