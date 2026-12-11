local ReplicatedStorage = game:GetService("ReplicatedStorage")

local parentModule = require(script.Parent)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local Seasons = require(ReplicatedStorage.Shared.Data.Seasons)
local UILabs = require(ReplicatedStorage.Packages.UILabs)

local createElement = React.createElement
local useMemo = React.useMemo

local v = {}
local maxValue = 0

for k, season in Seasons.Seasons do
	table.insert(v, k)
	maxValue = math.max(maxValue, #season.tiers)
end

table.sort(v, function(a, b): boolean
	local unixTimestamp = Seasons.Seasons[a].startsAt.UnixTimestamp
	local unixTimestamp2 = Seasons.Seasons[b].startsAt.UnixTimestamp

	if unixTimestamp == unixTimestamp2 then
		return a < b
	end

	return unixTimestamp2 < unixTimestamp
end)

local function BattlepassStory(p)
	local season = p.controls.Season
	local rank = p.controls.Rank
	local premium = p.controls.Premium
	local claimRewards = p.controls.ClaimRewards

	local v2 = useMemo(function()
		local tiers = Seasons.Seasons[season].tiers
		local v2 = math.min(rank, #tiers)
		local tiers2 = {}

		if claimRewards then
			for i = 1, v2 do
				table.insert(tiers2, { index = i, battlepass = false })

				if premium then
					table.insert(tiers2, { index = i, battlepass = true })
				end
			end
		end

		return {
			[season] = {
				experience = not (v2 > 0) and 0 or tiers[v2].experience,
				battlepass = premium,
				tiers = tiers2
			}
		}
	end, { season, rank, premium, claimRewards })

	return createElement("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, {
		[season] = createElement(parentModule, {
			Visible = p.controls.Visible,
			name = season,
			data = v2
		})
	})
end

return {
	react = React,
	reactRoblox = ReactRoblox,
	controls = {
		Season = UILabs.Choose(v),
		Rank = UILabs.Slider(0, 0, maxValue, 1),
		Premium = UILabs.Boolean(false),
		ClaimRewards = UILabs.Boolean(true),
		Visible = UILabs.Boolean(true)
	},
	story = function(p)
		return createElement(BattlepassStory, p)
	end
}