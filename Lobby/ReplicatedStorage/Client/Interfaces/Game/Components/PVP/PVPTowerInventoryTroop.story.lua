local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local PVPTowerInventoryTroop = require(script.Parent.PVPTowerInventoryTroop)

local createElement = React.createElement
local useEffect = React.useEffect
local useState = React.useState

return function(p)
	local element = createElement(function()
		return createElement(PVPTowerInventoryTroop, {
			Size = UDim2.fromOffset(118, 118),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			name = "War Machine",
			icon = 6883317252,
			banning = true,
			clicked = function() end
		})
	end)

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end