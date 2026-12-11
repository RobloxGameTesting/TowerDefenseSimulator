local ReplicatedStorage = game:GetService("ReplicatedStorage")

local IconButton = require(script.Parent.IconButton)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local createElement = React.createElement

return function(p)
	local element = createElement(IconButton, {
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