local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)

local createElement = React.createElement

local function MatchmakingPvpArtwork(p)
	local image = p.ranked and 120068087064373 or 113772329697782
	local image2

	if p.ranked then
		image2 = p.teamSize == 2 and 122391824849328 or 76949470576285
	else
		image2 = p.teamSize == 2 and 87184116814466 or 130127513715986
	end

	return createElement(
		"Frame",
		{
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Size = UDim2.fromScale(1, 1)
		},
		{
			Background = createElement(ImageLabel, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Image = image,
				Position = UDim2.fromScale(0.5, 0.5),
				ScaleType = Enum.ScaleType.Crop,
				Size = UDim2.fromScale(1.1, 1.1),
				ZIndex = 1,
				disableSpinner = true
			}),
			Foreground = createElement(ImageLabel, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Image = image2,
				Position = UDim2.fromScale(0.5, 0.5),
				ScaleType = Enum.ScaleType.Fit,
				Size = UDim2.fromScale(1.1, 1.1),
				ZIndex = 2,
				disableSpinner = true
			})
		}
	)
end

return React.memo(MatchmakingPvpArtwork)