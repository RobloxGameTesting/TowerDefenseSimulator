local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PVPLeaderboardEntry = require(script.Parent.PVPLeaderboardEntry)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement

return function(p)
	local integer = Random.new():NextInteger(0, 1000)
	local element = createElement(PVPLeaderboardEntry, {
		size = UDim2.fromOffset(300, 75),
		position = UDim2.fromScale(0.5, 0.5),
		anchorPoint = Vector2.new(0.5, 0.5),
		globalRank = 1,
		rank = Enum2.Rank.GeneralI,
		userId = 19004289,
		userName = "OutOfBears",
		displayName = "Bear",
		wins = integer,
		losses = math.round(integer * Random.new():NextNumber(0.2, 0.8))
	})

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end