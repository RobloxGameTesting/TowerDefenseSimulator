local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local TagPreview = require(script.Parent.TagPreview)
local UILabs = require(ReplicatedStorage.Packages.UILabs)

local function SolarRequiemNametagsStory(p)
	return React.createElement(TagPreview, {
		Size = UDim2.fromScale(1, 1),
		name = p.controls.tag,
		text = p.controls.text,
		showPlayer = p.controls.showPlayer,
		playing = p.controls.playing
	})
end

return {
	react = React,
	reactRoblox = ReactRoblox,
	controls = {
		tag = UILabs.Choose({
			"Comet",
			"Space Debris",
			"Eclipse",
			"Lunar Eclipse",
			"Super Nova",
			"Solar",
			"Stardust"
		}),
		text = "@BelowNatural",
		showPlayer = true,
		playing = true
	},
	story = SolarRequiemNametagsStory
}