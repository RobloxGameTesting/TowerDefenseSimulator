local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local ShopIcon = require(script.Parent.ShopIcon)

local createElement = React.createElement

return function(p)
	local element = createElement(function()
		return createElement(ShopIcon, {
			position = UDim2.fromScale(0.5, 0.5),
			size = UDim2.fromScale(0.3, 0.3),
			anchorPoint = Vector2.new(0.5, 0.5),
			banner = "FREE SKIN!",
			icon = 107057329781154,
			text = "Plush DJ Skin"
		}, {
			sizeConstraint = createElement("UISizeConstraint", { MaxSize = Vector2.new(1e999, 200) })
		})
	end)

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end