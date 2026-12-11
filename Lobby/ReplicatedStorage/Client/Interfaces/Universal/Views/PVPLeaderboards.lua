local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ClientAtoms = require(ReplicatedStorage.Shared.Modules.ClientAtoms)
local PVPConstants = require(ReplicatedStorage.Shared.Modules.PVPConstants)

local PVPLeaderboardEntry = require(ReplicatedStorage.Client.Interfaces.Universal.Components.PVP.PVPLeaderboardEntry)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)
local useAtom = require(ReplicatedStorage.Client.Interfaces.Hooks.useAtom)
local useTagged = require(ReplicatedStorage.Client.Interfaces.Hooks.useTagged)

local createPortal = ReactRoblox.createPortal
local createElement = React.createElement
local useEffect = React.useEffect

local function getTimeDelta(unixTimestamp: number) -- 1 equivalent call inferred from this helper
	return (math.ceil((unixTimestamp - workspace:GetServerTimeNow()) / 86400))
end

local memo = React.memo(function(p)
	local state = p.state or "pvpLeaderboardPlayers"
	local v = useAtom(ClientAtoms[state])

	local children = {
		list = createElement("UIListLayout", {
			Padding = UDim.new(-0.02, 0),
			SortOrder = Enum.SortOrder.LayoutOrder,
			ItemLineAlignment = Enum.ItemLineAlignment.Start
		}),
		padding = createElement("UIPadding", { PaddingRight = UDim.new(0, 4) })
	}

	for k, v2 in v or {} do
		children[tostring(k)] = createElement(PVPLeaderboardEntry, {
			layoutOrder = k,
			userId = v2.userId,
			globalRank = k,
			rank = v2.rank,
			wins = v2.wins,
			losses = v2.losses
		})
	end

	return createElement(React.Fragment, nil, children)
end)

return function()
	local v = useTagged("PVP_LEADERBOARD", workspace)

	local reduced = tbl.reduce(v, function(list, instance)
		local scrollingFrame = instance:FindFirstChildWhichIsA("ScrollingFrame", true)

		if not scrollingFrame then
			return list
		end

		list[#list + 1] = createPortal({
			leaderboard = createElement(memo, {
				state = instance.Parent:GetAttribute("Type")
			})
		}, scrollingFrame)

		return list
	end, {})

	useEffect(function()
		local lastSeason = PVPConstants.getLastSeason()
		local timeDelta = getTimeDelta(lastSeason.endsAt.UnixTimestamp) -- inferred equivalent call

		if not lastSeason then
			return
		end

		for _, v2 in v do
			local season = v2:FindFirstChild("Season")
			local seasonDays = v2:FindFirstChild("SeasonDays")

			if season then
				season.Text = lastSeason.name
			end

			if not seasonDays then
				continue
			end

			local text

			if timeDelta < 0 then
				text = `Season Ended {-timeDelta} days ago`
			else
				text = `Season Ends in {timeDelta} days`
			end

			seasonDays.Text = text
		end
	end, { v })

	return createElement(React.Fragment, nil, reduced)
end