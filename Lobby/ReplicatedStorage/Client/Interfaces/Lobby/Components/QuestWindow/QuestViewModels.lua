local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ClientAdapter = require(ReplicatedStorage.Shared.Data.Quests.ClientAdapter)
local Comma = require(ReplicatedStorage.Client.Modules.Comma)
local CrateDisplayName = require(ReplicatedStorage.Client.Interfaces.CrateDisplayName)
local Icons = require(ReplicatedStorage.Client.Interfaces.Icons)
local Icons2 = require(ReplicatedStorage.Shared.Data.Icons)
require(ReplicatedStorage.Shared.Types.QuestTypes)

local QuestViewModels = {}
QuestViewModels.ClientAdapter = ClientAdapter
local v = {
	coins = { Icons.CoinsTiny, Icons.CoinsSmall, Icons.CoinsChest, Icons.CoinsChestBig },
	gems = { Icons.GemsTiny, Icons.GemsSmall, Icons.GemsChest, Icons.GemsChestBig },
	xp = Icons.Experience,
	xmas2023 = Icons.XmasPresent,
	crates = Icons2.Crates,
	tower = Icons2.Towers
}

local function iconFromBucket(list, amount: number) -- 2 equivalent calls inferred from this helper
	if type(list) ~= "table" then
		return list
	end

	if amount >= 1000 then
		return list[4]
	end

	if amount >= 100 then
		return list[3]
	end

	return if amount >= 10 then list[2] else list[1]
end

local function titleCaseWords(value: string)
	local v2 = string.gsub(value, "[_%-]+", " ")
	local v3 = {}

	for k in string.gmatch(v2, "%S+") do
		table.insert(v3, string.upper((string.sub(k, 1, 1))) .. string.lower((string.sub(k, 2))))
	end

	return table.concat(v3, " ")
end

function QuestViewModels.getRewardIcon(data)
	local kind = data.type
	local amount = data.amount or 1

	if kind == "currency" then
		return iconFromBucket(v[data.currency], amount) -- inferred equivalent call
	elseif kind == "tower" then
		local v2 = v.tower[data.tower]

		if v2 then
			return v2[data.skin or "Default"] or v2.Default
		end

		return nil
	else
		if kind == "crates" then
			return v.crates[data.crate]
		end

		return iconFromBucket(v[kind], amount) -- inferred equivalent call
	end
end

function QuestViewModels.getRewardValue(data)
	if data.type == "tower" then
		return data.skin or data.tower or "Tower"
	end

	if data.type == "crates" then
		return data.crate or tostring(data.amount or 1)
	end

	if data.type == "nametag" or data.type == "tag" then
		return data.tag or data.name or "Tag"
	end

	return Comma(data.amount or 1)
end

function QuestViewModels.getRewardName(data)
	if type(data.displayName) == "string" and data.displayName ~= "" then
		return data.displayName
	end

	if type(data.name) == "string" and data.name ~= "" then
		return data.name
	end

	if data.type == "currency" then
		if data.currency == "coins" then
			return "Coins"
		end

		if data.currency == "gems" then
			return "Gems"
		end

		if type(data.currency) == "string" and data.currency ~= "" then
			return titleCaseWords(data.currency)
		end

		return "Currency"
	end

	if data.type == "xp" then
		return "Experience"
	end

	if data.type == "crates" then
		if type(data.crate) == "string" and data.crate ~= "" then
			return CrateDisplayName.withSuffix(data.crate)
		end

		return "Crate"
	elseif data.type == "tower" then
		if type(data.skin) == "string" and data.skin ~= "" then
			if type(data.tower) == "string" and data.tower ~= "" then
				return `{data.skin} {data.tower}`
			end

			return data.skin
		elseif type(data.tower) == "string" and data.tower ~= "" then
			return data.tower
		else
			return "Tower"
		end
	elseif data.type == "nametag" or data.type == "tag" then
		if type(data.tag) == "string" and data.tag ~= "" then
			return data.tag
		end

		if type(data.name) == "string" and data.name ~= "" then
			return data.name
		end

		return "Name Tag"
	elseif type(data.type) == "string" and data.type ~= "" then
		return titleCaseWords(data.type)
	else
		return "Reward"
	end
end

function QuestViewModels.toRewardItemProps(data, layoutOrder: number)
	local rewardItemProps = {
		RewardValue = QuestViewModels.getRewardValue(data),
		RewardName = QuestViewModels.getRewardName(data),
		RewardIcon = QuestViewModels.getRewardIcon(data),
		RewardCrate = 0,
		RewardNametag = 0,
		RewardType = 0,
		LayoutOrder = 0
	}
	local rewardCrate

	if data.type == "crates" then
		rewardCrate = data.crate
	end

	rewardItemProps.RewardCrate = rewardCrate
	local rewardNametag

	if data.type == "nametag" or data.type == "tag" then
		rewardNametag = data.tag or data.name
	end

	rewardItemProps.RewardNametag = rewardNametag

	rewardItemProps.RewardType = data.type
	rewardItemProps.LayoutOrder = layoutOrder
	return rewardItemProps
end

function QuestViewModels.formatSecondsLeft(p: number)
	local v2 = math.max(0, (math.ceil(p)))
	local v3 = math.floor(v2 / 86400)
	local v4 = math.floor(v2 % 86400 / 3600)
	local v5 = math.floor(v2 % 3600 / 60)
	local v6 = v2 % 60
	local v7 = string.format("%02d:%02d:%02d", v4, v5, v6)

	if v3 > 0 then
		return `{v3}d {v7}`
	end

	return v7
end

function QuestViewModels.formatTimeLeft(p: number?)
	if p then
		return QuestViewModels.formatSecondsLeft(p - workspace:GetServerTimeNow())
	end

	return nil
end

function QuestViewModels.getSectionTitle(p: string)
	if p == "daily" then
		return "Daily Quests"
	elseif p == "weekly" then
		return "Weekly Quests"
	elseif p == "seasonal" then
		return "Seasonal Quests"
	elseif p == "missions" then
		return "Active Missions"
	end

	local v2 = titleCaseWords(p)

	if v2 == "" then
		return "Quests"
	end

	local v3 = string.lower(v2)

	if string.find(v3, "quest", 1, true) or string.find(v3, "mission", 1, true) then
		return v2
	end

	return `{v2} Quests`
end

function QuestViewModels.getGroupAccent(p: string?)
	if p == "weekly" then
		return Color3.fromRGB(255, 112, 126)
	elseif p == "seasonal" then
		return Color3.fromRGB(0, 170, 255)
	elseif p == "missions" then
		return Color3.fromRGB(112, 180, 255)
	end

	return Color3.fromRGB(255, 216, 92)
end

function QuestViewModels.getActionColor(p: string?)
	if p == "claim" then
		return Color3.fromRGB(10, 220, 80)
	elseif p == "cancelMission" then
		return Color3.fromRGB(255, 80, 80)
	elseif p == "purchaseMission" then
		return Color3.fromRGB(84, 218, 93)
	end

	if p == "track" or p == "untrack" then
		return Color3.fromRGB(72, 159, 255)
	end

	return Color3.fromRGB(0, 170, 255)
end

function QuestViewModels.getProgressText(p)
	local progress = ClientAdapter.getProgress(p)
	return `{Comma((math.min(progress.totalCurrent, progress.totalAmount)))} / {Comma(progress.totalAmount)}`
end

function QuestViewModels.getMissionPriceText(p)
	if p.price and not (p.price <= 0) then
		return `{Comma(p.price)} {p.currency or "coins"}`
	end

	return nil
end

return QuestViewModels