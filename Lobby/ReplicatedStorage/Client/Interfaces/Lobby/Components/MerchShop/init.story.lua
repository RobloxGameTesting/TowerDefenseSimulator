local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local parentModule = require(script.Parent)

local createElement = React.createElement

return function(p)
	local element = createElement(function()
		return createElement(parentModule, {
			visible = true,
			anchorPoint = Vector2.new(0.5, 0.5),
			position = UDim2.fromScale(0.5, 0.5),
			size = UDim2.fromScale(0.8, 0.8),
			aspectRatio = 1.5,
			header = "MERCH SHOP",
			items = {},
			onClose = function() end
		})
	end)

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end