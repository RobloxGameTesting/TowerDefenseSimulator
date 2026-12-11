local ReplicatedStorage = game:GetService("ReplicatedStorage")

local HalloweenArrivalPrompt = require(script.Parent.HalloweenArrivalPrompt)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local UILabs = require(ReplicatedStorage.Packages.UILabs)

local function Story(p)
	local visible, v = React.useBinding(p.controls.visible)

	React.useEffect(function()
		v(p.controls.visible)
	end, { p.controls.visible })

	return React.createElement(HalloweenArrivalPrompt, {
		visible = visible,
		onAction = function()
			v(false)
		end,
		onClose = function()
			v(false)
		end
	})
end

return {
	react = React,
	reactRoblox = ReactRoblox,
	controls = { visible = UILabs.Boolean(true) },
	story = Story
}