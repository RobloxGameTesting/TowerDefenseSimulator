local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Icons = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Icons)
local NewsButton = require(script.Parent.NewsButton)
local React = require(ReplicatedStorage.Shared.UI.React)

local function Story(p)
	local state, setState = React.useState(false)
	local available = p.controls.available
	local v = { icon = Icons.Coins, text = "100" }
	local v2 = { icon = Icons.Gems, text = "3,000" }
	local prices = p.controls.combined and { v, v2 } or p.controls.gems and { v2 } or { v }

	local createElement = React.createElement
	local v3 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Color = 0,
		Text = 0,
		Prices = 0,
		Clicked = 0
	}
	local color

	if not available then
		color = Color3.fromRGB(108, 108, 108)
	end

	v3.Color = color
	v3.Text = not available and "Off Sale" or state and "Purchased" or nil

	if not available or state then
		prices = nil
	end

	v3.Prices = prices
	v3.Clicked = available and function()
		setState(true)
	end or nil
	return createElement(NewsButton, v3)
end

return {
	react = React,
	reactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox),
	controls = { available = true, gems = false, combined = false },
	story = Story
}