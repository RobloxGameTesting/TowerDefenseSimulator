local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local UILabs = require(ReplicatedStorage.Packages.UILabs)

local MatchmakingCard = require(script.Parent.MatchmakingCard)
local MatchmakingStyle = require(script.Parent.MatchmakingStyle)

local createElement = React.createElement

local function MatchmakingCardStory(p)
	return createElement(
		"Frame",
		{
			BackgroundColor3 = MatchmakingStyle.colors.background,
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1)
		},
		{
			Card = createElement(MatchmakingCard, {
				difficultyArtwork = p.controls.LayeredArtwork and {
					fadeColor = Color3.fromRGB(45, 20, 65),
					background = {
						image = 97114317696329,
						imageColor = Color3.fromRGB(200, 220, 255),
						imageTransparency = 0.15,
						backgroundColor = Color3.fromRGB(40, 40, 60),
						backgroundTransparency = 0.5,
						scaleType = Enum.ScaleType.Crop,
						scale = 1.2,
						offset = UDim2.fromScale(0, 0),
						parallaxStrength = 0.5
					},
					character = {
						image = 139606842766700,
						imageColor = Color3.fromRGB(255, 220, 240),
						imageTransparency = 0.1,
						backgroundColor = Color3.fromRGB(80, 30, 70),
						backgroundTransparency = 0.7,
						scaleType = Enum.ScaleType.Fit,
						scale = 1.4,
						offset = UDim2.fromScale(0.1, -0.1),
						parallaxStrength = 1.5
					}
				} or nil,
				image = 122888714711215,
				onActivated = function() end,
				parallaxEnabled = p.controls.Parallax,
				parallaxSensitivity = p.controls.Sensitivity,
				size = UDim2.fromOffset(420, 338),
				subtitle = "Move the pointer across the artwork.",
				title = "Easy"
			})
		}
	)
end

return {
	react = React,
	reactRoblox = ReactRoblox,
	controls = {
		Parallax = UILabs.Boolean(true),
		Sensitivity = UILabs.Slider(2, 0, 4, 0.25),
		LayeredArtwork = UILabs.Boolean(false)
	},
	story = MatchmakingCardStory
}