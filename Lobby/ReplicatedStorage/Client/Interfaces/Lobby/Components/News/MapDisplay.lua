local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement

return function(props)
	return createElement(
		"Frame",
		{
			Size = UDim2.new(0.919, 0, 0, 45),
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = 0.8,
			LayoutOrder = props.LayoutOrder
		},
		{
			uiCorner = createElement("UICorner", { CornerRadius = UDim.new(0, 4) }),
			uiStroke = createElement("UIStroke", {
				Color = Color3.fromRGB(104, 104, 104),
				Thickness = 1,
				Transparency = 0.2
			}),
			subject = createElement("TextLabel", {
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				Text = props.MapName,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextSize = 20,
				TextXAlignment = Enum.TextXAlignment.Left,
				LayoutOrder = 0,
				FontFace = Font.fromEnum(Enum.Font.SourceSansSemibold)
			}, {
				uiPadding = createElement("UIPadding", {
					PaddingLeft = UDim.new(0, 8),
					PaddingRight = UDim.new(0, 8)
				})
			}),
			mapIcon = createElement("ImageLabel", {
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(0.7, 1),
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.fromScale(1, 0.5),
				Image = "rbxassetid://" .. props.MapIcon,
				ImageTransparency = 0,
				LayoutOrder = 1,
				ScaleType = Enum.ScaleType.Crop
			}, {
				uiCorner = createElement("UICorner", { CornerRadius = UDim.new(0, 4) }),
				uiGradient = createElement("UIGradient", {
					Rotation = 180,
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0),
						NumberSequenceKeypoint.new(0.5, 0),
						NumberSequenceKeypoint.new(1, 1)
					})
				})
			})
		}
	)
end