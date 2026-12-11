local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PVPTowerInventoryHotbar = require(script.Parent.PVPTowerInventoryHotbar)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement

return function(p)
	local element = createElement(function()
		return createElement(PVPTowerInventoryHotbar, {
			Size = UDim2.fromOffset(320, 108),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			items = { "Scout", "Soldier", "Engineer", "Pyromancer" }
		})
	end)

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end