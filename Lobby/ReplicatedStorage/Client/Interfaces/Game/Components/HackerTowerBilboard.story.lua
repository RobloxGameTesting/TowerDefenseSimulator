local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ui = ReplicatedStorage.Shared.UI

local HackerTowerBilboard = require(script.Parent.HackerTowerBilboard)
local React = require(ui.React)
local ReactRoblox = require(ui.ReactRoblox)

local createElement = React.createElement

local function story()
	return createElement(React.Fragment, nil, {
		tower1 = createElement(HackerTowerBilboard, {
			Model = workspace.Model,
			DisplayName = "Swarmer"
		})
	})
end

return function(p)
	local root = ReactRoblox.createRoot(p)
	root:render(createElement(story))

	return function()
		root:unmount()
	end
end