local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local PVPTeamPlayers = require(script.Parent.PVPTeamPlayers)

local createElement = React.createElement

return function(p)
	local element = createElement(function()
		return createElement(PVPTeamPlayers, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(1094, 128),
			Position = UDim2.fromScale(0.5, 0.5),
			player1 = 19004289,
			player2 = 49601674
		})
	end)

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end