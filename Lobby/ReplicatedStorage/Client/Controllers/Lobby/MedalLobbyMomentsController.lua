local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Asset = require(ReplicatedStorage.Shared.Modules.Asset)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local FFlagController = require(ReplicatedStorage.Client.Controllers.Shared.FFlagController)
local MedalClipController = require(ReplicatedStorage.Client.Controllers.Shared.MedalClipController)

local v = {
	Legendary = 4,
	Golden = 5,
	Exclusive = 6,
	Event = 7,
	Ultimate = 9
}

local v2 = FFlagController.get("medal.autoclipping.crate_skin_enabled", true)

local function getSkinInfo(p: string, p2: string) -- 1 equivalent call inferred from this helper
	local success, result = pcall(Asset, "Troops", p)

	if success and result then
		local properties = result.Properties
		local skinData = properties and properties.SkinData

		return skinData and skinData[p2]
	end

	return nil
end

local function getSkinRarityName(tower: string, skin: string) -- 1 equivalent call inferred from this helper
	local skinInfo = getSkinInfo(tower, skin) -- inferred equivalent call

	if skinInfo and skinInfo.Rarity then
		return Enum2.SkinRarity.ToString(skinInfo.Rarity)
	end

	return nil
end

local function normalizeSkinReward(data) -- 1 equivalent call inferred from this helper
	local troop = data.Troop or data.tower
	local skin = data.Skin or data.skin

	if troop and skin then
		return {
			crate = data.Name or data.crate,
			tower = troop,
			skin = skin
		}
	end

	return nil
end

local function findBestSkinReward(list)
	if type(list) ~= "table" then
		return nil
	end

	local v3 = 0
	local v4 = nil

	for _, v5 in not list[1] and { list } or list do
		local skinReward = normalizeSkinReward(v5) -- inferred equivalent call

		if not skinReward then
			continue
		end

		local skinRarityName = getSkinRarityName(skinReward.tower, skinReward.skin) -- inferred equivalent call
		local v6 = skinRarityName and v[skinRarityName]

		if not (v6 and v3 < v6) then
			continue
		end

		skinReward.rarity = skinRarityName
		v4 = skinReward
		v3 = v6
	end

	return v4
end

local function trackCrateResults(p: string, p2)
	if p ~= "skins" or not v2() then
		return false
	end

	local bestSkinReward = findBestSkinReward(p2)

	if bestSkinReward then
		return MedalClipController.TriggerClip("tds_rare_crate_skin", `{bestSkinReward.rarity} Skin Unboxed`, {
			duration = 30,
			captureDelayMs = 4500,
			contextTags = {
				event = "crate_skin",
				crate = bestSkinReward.crate,
				tower = bestSkinReward.tower,
				skin = bestSkinReward.skin,
				rarity = bestSkinReward.rarity
			},
			cooldown = 120
		})
	end

	return false
end

return {
	TrackCrateResults = function(p: string, p2)
		local success, result = pcall(trackCrateResults, p, p2)

		if success then
			return result
		end

		warn(`Medal crate clip tracking failed: {result}`)
		return false
	end
}