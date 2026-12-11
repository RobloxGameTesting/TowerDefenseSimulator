local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MoonliteVideo = require(script.Parent.MoonliteVideo)
local React = require(ReplicatedStorage.Shared.UI.React)

local function Story(p)
	local ref = React.useRef(nil)
	local onVideoRef = React.useCallback(function(current)
		local current2 = ref.current

		if current2 and current2 ~= current then
			current2:Pause()
			current2.Video = ""
		end

		ref.current = current
	end, {})
	React.useEffect(function()
		local current = ref.current

		if current then
			if p.controls.playing then
				current:Play()
			else
				current:Pause()
			end
		end
	end, { p.controls.playing, p.controls.assetId })
	return React.createElement(
		"Frame",
		{
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.fromRGB(20, 22, 26),
			BorderSizePixel = 0
		},
		{
			Video = React.createElement(MoonliteVideo.Component, {
				assetId = p.controls.assetId,
				overlayText = p.controls.overlayText,
				fit = p.controls.stretch and "Stretch" or p.controls.cover and "Cover" or "Contain",
				volume = 0,
				looped = true,
				onVideoRef = onVideoRef
			}),
			Hint = React.createElement("TextLabel", {
				Size = UDim2.new(1, -24, 0, 32),
				Position = UDim2.fromOffset(12, 12),
				BackgroundColor3 = Color3.fromRGB(20, 22, 26),
				BackgroundTransparency = 0.15,
				BorderSizePixel = 0,
				Text = "Set an accessible video asset ID, then resize the preview.",
				TextColor3 = Color3.fromRGB(230, 233, 238),
				TextSize = 14,
				TextWrapped = true,
				ZIndex = 10
			})
		}
	)
end

return {
	react = React,
	reactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox),
	controls = {
		assetId = "rbxassetid://5608411652",
		overlayText = "THIS IS A PLACE HOLDER",
		playing = true,
		cover = false,
		stretch = false
	},
	story = Story
}