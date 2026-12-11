local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)
local React = require(ReplicatedStorage.Shared.UI.React)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)

local createElement = React.createElement

return function(p)
	return createElement(ImageLabel, {
		Image = `rbxthumb://type=AvatarHeadShot&id={p.userId}&w=150&h=150`,
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 0.85,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.new(0, 16, 0.5, 16),
		Size = UDim2.fromOffset(64, 64)
	}, {
		uiCorner = createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
		level = createElement(TextLabel, {
			FontWeight = "Heavy",
			Text = `Lv. {p.level}`,
			TextColor3 = Color3.fromRGB(0, 170, 255),
			TextSize = 16,
			Position = UDim2.fromScale(0.5, 1),
			Size = UDim2.fromOffset(32, 16),
			StrokeThickness = 2
		})
	})
end