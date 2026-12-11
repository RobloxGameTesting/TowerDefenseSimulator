local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Currency = require(script.Parent.Currency)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local createElement = React.createElement

return function(p)
	local element = createElement(Currency, {
		anchorPoint = Vector2.new(0.5, 0.5),
		position = UDim2.fromScale(0.5, 0.5),
		type = "Coins",
		value = 10000000000000,
		clicked = function()
			print("Currency clicked!")
		end
	})

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end