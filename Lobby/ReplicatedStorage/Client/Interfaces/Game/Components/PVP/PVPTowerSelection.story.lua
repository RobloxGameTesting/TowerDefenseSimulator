local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PVPTowerSelection = require(script.Parent.PVPTowerSelection)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement

return function(p)
	local element = createElement(function()
		React.useEffect(function() end, {})

		return createElement(PVPTowerSelection, {})
	end)

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end