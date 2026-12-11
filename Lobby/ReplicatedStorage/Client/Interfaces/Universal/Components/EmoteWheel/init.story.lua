local ReplicatedStorage = game:GetService("ReplicatedStorage")

local parentModule = require(script.Parent)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement

local function Story()
	return React.createElement(parentModule, {
		page = 1,
		maxPages = 8,
		items = {
			{ name = "Mind Blown", icon = 18609742225 },
			{ name = "Mind Blown", icon = 18609742225 },
			{ name = "Mind Blown", icon = 18609742225 },
			{ name = "Mind Blown", icon = 18609742225 },
			{ name = "Mind Blown", icon = 18609742225 },
			{ name = "Mind Blown", icon = 18609742225 }
		}
	}, {})
end

return function(p)
	local root = ReactRoblox.createRoot(p)
	root:render(createElement(Story))

	return function()
		root:unmount()
	end
end