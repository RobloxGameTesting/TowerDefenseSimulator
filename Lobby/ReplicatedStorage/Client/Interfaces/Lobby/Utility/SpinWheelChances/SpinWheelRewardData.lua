local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Asset = require(ReplicatedStorage.Shared.Modules.Asset)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local Icons = require(ReplicatedStorage.Client.Interfaces.Icons)
local SharedDailyRewards = require(ReplicatedStorage.Shared.Modules.SharedDailyRewards)

local v = {
	Coins = Icons.CoinsTiny,
	Gems = Icons.GemsTiny,
	Revive = Icons.Revive,
	Timescale = Icons.Timescale,
	Spin = Icons.Spin
}

local v2 = {
	Coins = "Coins",
	Gems = "Gems",
	Revive = "Revive Ticket",
	Timescale = "Time Scale Ticket",
	Spin = "Spin Ticket"
}

local v3 = {
	["Revive Ticket"] = "Revive Tickets",
	["Time Scale Ticket"] = "Time Scale Tickets",
	["Spin Ticket"] = "Spin Tickets"
}

local function getRewardKey(p)
	local v4 = {}

	for k, v5 in p.value do
		v4[k] = tostring(v5)
	end

	return `{p.type}:{table.concat(v4, ":")}`
end

local function pluralize(value: string, p: number?) -- 4 equivalent calls inferred from this helper
	if p == 1 then
		return value
	end

	local v4 = v3[value]

	if v4 then
		return v4
	end

	if value:sub(-1) == "s" then
		return value
	end

	return `{value}s`
end

local function getAmount(list)
	for i = #list, 1, -1 do
		local item = list[i]

		if typeof(item) == "number" then
			return item
		end
	end

	return nil
end

local function formatRewardName(p: string, p2: number?, p3: string)
	if not p2 then
		return p
	end

	if p3 == "Currency" then
		p = pluralize(p, p2) -- inferred equivalent call
		return `{p2} {p}`
	elseif p2 > 1 then
		return `{p2}x {p}`
	else
		return p
	end
end

local function resolveImage(value) -- 5 equivalent calls inferred from this helper
	if typeof(value) == "number" then
		return `rbxassetid://{value}`
	end

	return value or ""
end

local function getRewardPresentation(p)
	local kind = p.type
	local value = p.value
	local flag = true
	local v4

	for i = #value, 1, -1 do
		v4 = value[i]

		if typeof(v4) == "number" then
			flag = false
			break
		end
	end

	if flag then
		v4 = nil
	end

	if kind == "Currency" then
		local v5 = value[1]
		local name = v2[v5] or v5

		local v6 = { icon = resolveImage(v[v5]), name = 0 } -- inferred equivalent call

		if v4 then
			if "Currency" == "Currency" then
				name = pluralize(name, v4) -- inferred equivalent call
				name = `{v4} {name}`
			elseif v4 > 1 then
				name = `{v4}x {name}`
			end
		end

		v6.name = name
		return v6
	elseif kind == "Consumable" then
		local asset = Asset("Consumables", value[1])
		local displayName = asset.DisplayName or asset.Name or value[1]

		local v5 = { icon = resolveImage(asset.Icon), name = 0 } -- inferred equivalent call

		if v4 then
			if "Consumable" == "Currency" then
				displayName = pluralize(displayName, v4) -- inferred equivalent call
				displayName = `{v4} {displayName}`
			elseif v4 > 1 then
				displayName = `{v4}x {displayName}`
			end
		end

		v5.name = displayName
		return v5
	elseif kind == "Crate" then
		local asset = Asset("NewCrates", value[1])
		local name

		if asset.DisplayName and asset.DisplayName ~= "" then
			name = asset.DisplayName
		else
			name = value[1]
		end

		local v5 = { icon = resolveImage(asset.Icon), name = 0 } -- inferred equivalent call

		if v4 then
			if "Crate" == "Currency" then
				name = pluralize(name, v4) -- inferred equivalent call
				name = `{v4} {name}`
			elseif v4 > 1 then
				name = `{v4}x {name}`
			end
		end

		v5.name = name
		return v5
	elseif kind == "Skin" then
		local asset = Asset("Troops", value[1])
		local v5 = asset.Properties.SkinData and asset.Properties.SkinData[value[2]]
		local icon = v5 and v5.Icon or asset.Properties.Preview.Icon
		local name

		if v5 and v5.Name then
			name = v5.Name
		else
			name = value[2]
		end

		return { icon = resolveImage(icon), name = name } -- inferred equivalent call
	else
		if kind ~= "Tower" then
			return {
				icon = "",
				name = tostring(value[1] or kind)
			}
		end

		local asset = Asset("Troops", value[1])

		return {
			icon = resolveImage(asset.Properties.Preview.Icon), -- inferred equivalent call
			name = asset.Properties.DisplayName or value[1]
		}
	end
end

local function createRewardEntries()
	local v4 = {}
	local total = 0
	local spinRewardSegmentSet = {}

	for _, spinRewardSegment in SharedDailyRewards.SpinRewardSegments do
		local v5 = SharedDailyRewards.SpinRewardPool[spinRewardSegment]
		local v6 = SharedDailyRewards.SpinRewardWeights[spinRewardSegment] or 0

		if not (v5 and #v5 > 0 and v6 > 0) then
			continue
		end

		v4[spinRewardSegment] = (v4[spinRewardSegment] or 0) + 1
		total += v6
	end

	if total <= 0 then
		return {}
	end

	local layoutOrder = 1
	local rewardEntries = {}

	for _, spinRewardSegment in SharedDailyRewards.SpinRewardSegments do
		if spinRewardSegmentSet[spinRewardSegment] then
			continue
		end

		spinRewardSegmentSet[spinRewardSegment] = true

		local v5 = SharedDailyRewards.SpinRewardPool[spinRewardSegment]
		local v6 = SharedDailyRewards.SpinRewardWeights[spinRewardSegment] or 0
		local v7 = v4[spinRewardSegment] or 0

		if not v5 or (#v5 <= 0 or v7 <= 0 or v6 <= 0) then
			continue
		end

		local v8 = v7 * v6 / total * 10000

		for _, v9 in v5 do
			local rewardPresentation = getRewardPresentation(v9)
			table.insert(rewardEntries, {
				exactBasisPoints = v8,
				icon = rewardPresentation.icon,
				layoutOrder = layoutOrder,
				name = rewardPresentation.name,
				rarityBasisPoints = v8,
				rewardKey = getRewardKey(v9),
				rarity = spinRewardSegment,
				rarityName = Enum2.CrateItemRarity.ToString(spinRewardSegment)
			})

			layoutOrder += 1
		end
	end

	table.sort(rewardEntries, function(a, b): boolean
		if a.exactBasisPoints == b.exactBasisPoints then
			return a.layoutOrder < b.layoutOrder
		end

		return a.exactBasisPoints > b.exactBasisPoints
	end)

	return rewardEntries
end

local function formatChance(p: number)
	return string.format("%.2f%%", p / 100)
end

return { Entries = createRewardEntries(), FormatChance = formatChance, GetRewardKey = getRewardKey }