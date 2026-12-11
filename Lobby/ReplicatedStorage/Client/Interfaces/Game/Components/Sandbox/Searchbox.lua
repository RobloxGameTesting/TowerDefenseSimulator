local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement

return function(p)
	return createElement(
		"Frame",
		{
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 45)
		},
		{
			stroke = createElement("UIStroke", {
				Thickness = 1,
				Color = Color3.new(1, 1, 1),
				Transparency = 0.4
			}),
			dropShadow = createElement("ImageLabel", {
				Image = "rbxassetid://9239716855",
				ImageTransparency = 0.2,
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(14, 14, 64, 24),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.new(1, 14, 1, 14),
				ZIndex = -1
			}),
			content = createElement(
				"Frame",
				{
					Size = UDim2.new(1, -20, 1, -15),
					Position = UDim2.fromScale(0.5, 0.5),
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1
				},
				{
					listLayout = createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Horizontal,
						HorizontalAlignment = Enum.HorizontalAlignment.Left,
						SortOrder = Enum.SortOrder.LayoutOrder,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						Padding = UDim.new(0, 10)
					}),
					icon = createElement("ImageLabel", {
						Image = "rbxassetid://10762683760",
						AnchorPoint = Vector2.new(0, 0.5),
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1,
						Position = UDim2.new(0, 8, 0.5, 0),
						Size = UDim2.fromScale(1, 1),
						SizeConstraint = Enum.SizeConstraint.RelativeYY,
						LayoutOrder = 0
					}),
					search = createElement("TextBox", {
						FontFace = Font.new(
							"rbxasset://fonts/families/GothamSSm.json",
							Enum.FontWeight.Bold,
							Enum.FontStyle.Normal
						),
						PlaceholderText = p.Text or "Search for Maps",
						Text = "",
						TextColor3 = Color3.fromRGB(255, 255, 255),
						TextScaled = true,
						TextSize = 14,
						TextWrapped = true,
						TextXAlignment = Enum.TextXAlignment.Left,
						AnchorPoint = Vector2.new(0, 0.5),
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1,
						Position = UDim2.fromScale(0, 0.5),
						Size = UDim2.new(0, 0, 1, -12),
						LayoutOrder = 1,
						[React.Change.Text] = function(p2)
							if p.OnSearch then
								p.OnSearch(p2.Text:lower())
							end
						end
					}, {
						flex = createElement("UIFlexItem", { FlexMode = Enum.UIFlexMode.Grow })
					})
				}
			)
		}
	)
end