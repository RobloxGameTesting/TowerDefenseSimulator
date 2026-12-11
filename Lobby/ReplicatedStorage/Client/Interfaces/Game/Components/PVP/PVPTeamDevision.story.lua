local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local PVPTeamDevision = require(script.Parent.PVPTeamDevision)

local createElement = React.createElement

return function(p)
	local element = createElement(function()
		return createElement(PVPTeamDevision, {})
	end)

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end