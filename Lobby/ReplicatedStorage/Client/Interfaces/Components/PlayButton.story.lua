local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PlayButton = require(script.Parent.PlayButton)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement

return function(p)
	local element = createElement(PlayButton, {
		Size = UDim2.fromScale(0.08, 0.08),
		Position = UDim2.new(0.5, 0, 0.8, 20),
		AnchorPoint = Vector2.new(0.5, 0),
		Text = "Play",
		Clicked = function()
			print("Hello! I was clicked")
		end
	})

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end