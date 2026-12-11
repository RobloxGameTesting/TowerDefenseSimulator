local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local UILabs = require(ReplicatedStorage.Packages.UILabs)

local MatchmakingPvpArtwork = require(script.Parent.MatchmakingPvpArtwork)
local MatchmakingStyle = require(script.Parent.MatchmakingStyle)

local createElement = React.createElement

local function MatchmakingPvpArtworkStory(p)
	return createElement(
		"Frame",
		{
			BackgroundColor3 = MatchmakingStyle.colors.background,
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1)
		},
		{
			Artwork = createElement(
				"Frame",
				{
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromScale(0.8, 0.8)
				},
				{
					AspectRatio = createElement("UIAspectRatioConstraint", { AspectRatio = 1.5 }),
					Content = createElement(MatchmakingPvpArtwork, {
						ranked = p.controls.Ranked,
						teamSize = p.controls.TeamSize == "2v2" and 2 or 1
					})
				}
			)
		}
	)
end

return {
	react = React,
	reactRoblox = ReactRoblox,
	controls = {
		Ranked = UILabs.Boolean(false),
		TeamSize = UILabs.Choose({ "1v1", "2v2" })
	},
	story = MatchmakingPvpArtworkStory
}