local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local TextMarquee = require(script.Parent.TextMarquee)

local createElement = React.createElement

return function(p)
	local element = createElement(TextMarquee, {
		Size = UDim2.new(0, 200, 0, 50),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		TextSize = 50,
		Text = "Hellloooo mewious!"
	})

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end