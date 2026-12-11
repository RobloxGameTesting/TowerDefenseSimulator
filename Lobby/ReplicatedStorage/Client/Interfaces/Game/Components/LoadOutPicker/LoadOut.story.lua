local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoadOut = require(script.Parent.LoadOut)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement

return function(p)
	local element = createElement(function()
		return createElement(LoadOut, {
			Position = UDim2.fromOffset(50, 50),
			AnchorPoint = Vector2.new(0, 0),
			towers = {
				{ tower = "Scout", skin = "Golden" },
				{ tower = "Cowboy", skin = "Golden" },
				{ tower = "Soldier", skin = "Golden" },
				{ tower = "Accelerator", skin = "Vigilante" },
				{ tower = "Farm", skin = "Arcade" }
			}
		}, {})
	end)

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end