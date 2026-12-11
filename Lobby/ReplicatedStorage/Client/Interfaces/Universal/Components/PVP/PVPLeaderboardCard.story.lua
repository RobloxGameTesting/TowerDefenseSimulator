local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PVPLeaderboardCard = require(script.Parent.PVPLeaderboardCard)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement

return function(p)
	local integer = Random.new():NextInteger(0, 1000)
	local element = createElement(PVPLeaderboardCard, {
		size = UDim2.fromOffset(300, 75),
		position = UDim2.fromScale(0.5, 0.5),
		anchorPoint = Vector2.new(0.5, 0.5),
		userId = 19004289,
		userName = "OutOfBears",
		displayName = "Bear",
		rankIcon = 79552995243967,
		wins = integer,
		losses = math.round(integer * Random.new():NextNumber(0.2, 0.8))
	})

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end