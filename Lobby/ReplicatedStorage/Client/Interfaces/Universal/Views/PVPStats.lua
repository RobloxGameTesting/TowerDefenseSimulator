local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PVPConstants = require(ReplicatedStorage.Shared.Modules.PVPConstants)
local PVPProfileCard = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.PVPProfileCard)
local PVPUtilities = require(ReplicatedStorage.Shared.Modules.PVPUtilities)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)
local useCache = require(ReplicatedStorage.Client.Interfaces.Hooks.useCache)
local useTagged = require(ReplicatedStorage.Client.Interfaces.Hooks.useTagged)

local LocalPlayer = Players.LocalPlayer

local createPortal = ReactRoblox.createPortal
local createElement = React.createElement
local memo = React.memo(function(props)
	local rank = props.rank

	local v = PVPConstants.RANK_DATA[rank] or PVPConstants.RANK_DATA["-1"]

	local name = v.Name
	local icon = v.Icon

	return createElement(PVPProfileCard, {
		size = UDim2.fromScale(1, 1),
		position = UDim2.fromScale(0.5, 0.5),
		anchorPoint = Vector2.new(0.5, 0.5),
		aspectRatio = 0.904651,
		userId = LocalPlayer.UserId,
		userName = LocalPlayer.Name,
		displayName = LocalPlayer.DisplayName,
		rankName = name,
		rankIcon = icon,
		enemiesSent = props.enemiesSent or 0,
		enemiesKilled = props.enemiesKilled or 0,
		wins = props.wins or 0,
		losses = props.losses or 0,
		physical = true
	})
end)

return function()
	local v = useTagged("PVP_STATS", workspace)

	local wins = useCache("Values.PVPWins", 0)
	local losses = useCache("Values.PVPLosses", 0)
	local enemiesSent = useCache("Values.EnemiesSent", 0)
	local enemiesKilled = useCache("Values.EnemiesKilled", 0)
	local rating = useCache("RankedPVPRating.Rating", {}).Rating or -1
	local rankFromRating = PVPUtilities.getRankFromRating(rating)

	local reduced = tbl.reduce(v, function(list, p)
		list[#list + 1] = createPortal({
			leaderboard = createElement(memo, {
				rank = rankFromRating,
				wins = wins,
				losses = losses,
				enemiesSent = enemiesSent,
				enemiesKilled = enemiesKilled
			})
		}, p)

		return list
	end, {})

	return createElement(React.Fragment, nil, reduced)
end