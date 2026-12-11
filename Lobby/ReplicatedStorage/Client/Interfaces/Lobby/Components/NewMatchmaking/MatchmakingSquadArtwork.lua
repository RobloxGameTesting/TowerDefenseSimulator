local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)

local createElement = React.createElement

local function MatchmakingSquadArtwork(p)
	return createElement(
		"Frame",
		{
			BackgroundColor3 = Color3.fromRGB(88, 88, 88),
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Size = UDim2.fromScale(1, 1)
		},
		{
			Background = createElement(ImageLabel, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Image = p.backgroundImage,
				ImageColor3 = Color3.fromRGB(176, 176, 176),
				Position = UDim2.fromScale(0.5, 0.5),
				ScaleType = Enum.ScaleType.Crop,
				Size = UDim2.fromScale(1.2, 1.2),
				ZIndex = 1,
				disableSpinner = true
			}),
			BackgroundGradient = createElement("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(134, 137, 144)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(45, 47, 54))
				}),
				Rotation = 90
			}),
			Foreground = createElement(ImageLabel, {
				AnchorPoint = Vector2.new(0.5, 0.4),
				BackgroundTransparency = 1,
				Image = p.foregroundImage,
				Position = UDim2.fromScale(0.5, 0.5),
				ScaleType = Enum.ScaleType.Fit,
				Size = UDim2.fromScale(2, 2),
				ZIndex = 2,
				disableSpinner = true
			})
		}
	)
end

return React.memo(MatchmakingSquadArtwork)