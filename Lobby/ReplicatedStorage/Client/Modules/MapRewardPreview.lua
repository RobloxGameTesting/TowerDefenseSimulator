local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Comma = require(ReplicatedStorage.Client.Modules.Comma)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local FFlagController = require(ReplicatedStorage.Client.Controllers.Shared.FFlagController)
local GameModeData = require(ReplicatedStorage.Shared.Data.GameModeData)

local v = FFlagController.get("rewards.new_gamemode_rewards", {})

local v2 = { Normal = "Medium", Medium = "Normal" }

local v3 = { Easy = "Hardcore", Hardcore = "Hardcore", Hard = "Voidcore", Voidcore = "Voidcore" }

local v4 = {
	Currency = { Min = 100, Max = 100 },
	CurrencyLabel = "Coins",
	Experience = { Min = 50, Max = 50 }
}

local function getRewardRange(p: number?) -- 2 equivalent calls inferred from this helper
	if not p or p <= 0 then
		return nil
	end

	local v5 = math.round(p)

	return { Min = v5, Max = v5 }
end

local function getMapMultiplier(p, p2)
	if not p then
		return 1
	end

	local v5 = p[p2]

	if v5 ~= nil then
		return v5
	end

	local v6 = Enum2.Difficulty.ToString(p2) or tostring(p2)
	local v7 = p[v6]

	if v7 ~= nil then
		return v7
	end

	local v8 = v2[v6]

	if v8 then
		local v9 = p[v8]

		if v9 ~= nil then
			return v9
		end
	end

	return 1
end

local function getReplicatedDifficulty()
	local state = ReplicatedStorage:FindFirstChild("State")
	local difficulty = state and state:FindFirstChild("Difficulty")

	if difficulty and difficulty:IsA("StringValue") and difficulty.Value ~= "" then
		return difficulty.Value
	end

	local stateReplicators = ReplicatedStorage:FindFirstChild("StateReplicators")

	local gameStateReplicator = stateReplicators and stateReplicators:FindFirstChild("GameStateReplicator")
	local difficulty2 = gameStateReplicator and gameStateReplicator:GetAttribute("Difficulty")

	if typeof(difficulty2) == "string" and difficulty2 ~= "" then
		return difficulty2
	end

	return nil
end

local function getTriumphRewardTotal(p, p2: string?) -- 1 equivalent call inferred from this helper
	if p then
		return (p.Base and p.Base[p2] or 0) + (p.Win and p.Win[p2] or 0)
	end

	return 0
end

local function getConfigRewardPreview(p, p2: string?, p3: number) -- 2 equivalent calls inferred from this helper
	local triumphRewardTotal = getTriumphRewardTotal(p, p2) -- inferred equivalent call

	if triumphRewardTotal <= 0 then
		return nil
	end

	return getRewardRange(triumphRewardTotal * p3) -- inferred equivalent call
end

local function getNumberRangePreview(range: NumberRange?) -- 2 equivalent calls inferred from this helper
	if not range then
		return nil
	end

	return getRewardRange(range.Max) -- inferred equivalent call
end

local function getGameModeDataRewards(p: string?)
	local v5 = p and GameModeData[p]
	local rewards = v5 and v5.Rewards

	if not rewards then
		return nil
	end

	local currencyLabel = rewards.Gems and "Gems" or "Coins"

	return {
		Currency = getNumberRangePreview(rewards[currencyLabel]), -- inferred equivalent call
		CurrencyLabel = currencyLabel,
		Experience = getNumberRangePreview(rewards.Experience) -- inferred equivalent call
	}
end

local function getSurvivalRewards(p, value: string?)
	local v5 = value or "Fallen"

	local v6 = v()
	local v7 = v6 and next(v6) ~= nil
	local v8

	if v7 then
		local rewardMultiplier = v6.RewardMultiplier

		if rewardMultiplier then
			v8 = rewardMultiplier[p]

			if v8 == nil then
				local v9 = Enum2.Difficulty.ToString(p) or tostring(p)
				v8 = rewardMultiplier[v9]

				if v8 == nil then
					local v10 = v2[v9]

					if v10 then
						local v11 = rewardMultiplier[v10]
						v8 = v11 == nil and 1 or v11
					else
						v8 = 1
					end
				end
			end
		else
			v8 = 1
		end
	else
		v8 = 1
	end

	local currency

	if v7 then
		currency = getConfigRewardPreview(v6.Currency, v5, v8) -- inferred equivalent call
	end

	local experience

	if v7 then
		experience = getConfigRewardPreview(v6.Exp, v5, v8) -- inferred equivalent call
	end

	if not (currency and experience) then
		local gameModeDataRewards = getGameModeDataRewards(v5)
		currency = currency or gameModeDataRewards and gameModeDataRewards.Currency
		experience = experience or gameModeDataRewards and gameModeDataRewards.Experience
	end

	return { Currency = currency, CurrencyLabel = "Coins", Experience = experience }
end

local function getRewardDataKey(value: string?, value2: string?) -- 1 equivalent call inferred from this helper
	if value == "Hardcore" then
		return v3[value2 or ""] or "Hardcore"
	end

	if value2 and GameModeData[value2] then
		return value2
	end

	return if value and GameModeData[value] then value else nil
end

local MapRewardPreview = {}

function MapRewardPreview.GetModeRewards(p, value: string?, value2: string?)
	if typeof(value) ~= "string" then
		value = workspace:GetAttribute("GameMode")
	end

	if typeof(value) ~= "string" then
		value = nil
	end

	if typeof(value2) ~= "string" then
		value2 = getReplicatedDifficulty()
	end

	if value == "PVP" then
		return v4
	elseif value == "Survival" then
		return getSurvivalRewards(p, value2)
	end

	value = getRewardDataKey(value, value2) -- inferred equivalent call
	return getGameModeDataRewards(value) or getSurvivalRewards(p, value2)
end

function MapRewardPreview.FormatRange(p)
	if p.Min == p.Max then
		return Comma(p.Min)
	end

	return Comma(p.Min) .. "-" .. Comma(p.Max)
end

local function formatCompactNumber(min: number) -- 2 equivalent calls inferred from this helper
	if not (min >= 1000) then
		return (tostring(min))
	end

	local v5 = math.floor(min / 100 + 0.5) / 10

	if v5 % 1 == 0 then
		return tostring(v5) .. "K"
	end

	return string.format("%.1fK", v5)
end

function MapRewardPreview.FormatCompactRange(p)
	if p.Min == p.Max then
		return formatCompactNumber(p.Min)
	end

	return formatCompactNumber(p.Min) .. "-" .. formatCompactNumber(p.Max) -- inferred equivalent call
end

return MapRewardPreview