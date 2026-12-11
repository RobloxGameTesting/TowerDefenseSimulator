local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PVPLeaderboardRank = require(script.Parent.PVPLeaderboardRank)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement

return function(p)
	local element = createElement(PVPLeaderboardRank, {
		size = UDim2.fromOffset(55, 55),
		position = UDim2.fromScale(0.5, 0.5),
		anchorPoint = Vector2.new(0.5, 0.5),
		text = "#1"
	})

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end