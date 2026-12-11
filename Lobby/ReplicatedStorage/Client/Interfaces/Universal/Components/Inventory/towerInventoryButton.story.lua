local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local InventoryItem = require(script.Parent.InventoryItem)

local createElement = React.createElement

local function render()
	return createElement(InventoryItem, {
		towerName = "Scout",
		skin = "Plushie",
		owned = nil,
		selected = false,
		onClick = function()
			print("Clicked")
		end
	})
end

return function(p)
	local root = ReactRoblox.createRoot(p)
	root:render(createElement(render, {}))

	return function()
		root:unmount()
	end
end