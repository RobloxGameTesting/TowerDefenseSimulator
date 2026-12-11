local ReplicatedStorage = game:GetService("ReplicatedStorage")

local NumberedButton = require(script.Parent.NumberedButton)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local createElement = React.createElement

return function(p)
	local element = createElement(NumberedButton, {
		Icon = 12289762618,
		Color = Color3.fromRGB(43, 235, 0),
		Text = 1,
		Clicked = function()
			print("Hello! I was clicked")
		end
	})

	local blockingRoot = ReactRoblox.createBlockingRoot(p)
	blockingRoot:render(element)

	return function()
		blockingRoot:unmount()
	end
end