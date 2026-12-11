local ReplicatedStorage = game:GetService("ReplicatedStorage")

local FFlagController = require(ReplicatedStorage.Client.Controllers.Shared.FFlagController)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local MedalClipController = require(ReplicatedStorage.Client.Controllers.Shared.MedalClipController)
local PlayerReplicator = require(ReplicatedStorage.Client.Modules.Replicators.PlayerReplicator)

local v = { Deluxe = true, Golden = true, ["High Grade"] = true, Premium = true }

local v2 = FFlagController.get("medal.autoclipping.final_wave_enabled", true)
local v3 = FFlagController.get("medal.autoclipping.match_end_enabled", true)
local v4 = FFlagController.get("medal.autoclipping.rare_reward_enabled", true)

local v5 = nil
local v6 = false
local v7 = false

local function getState(p: string) -- 9 equivalent calls inferred from this helper
	return GameState.State and GameState.State:Get(p)
end

local function getGameContextTags(contextTags)
	local gameContextTags = {
		mode = getState("GameMode"), -- inferred equivalent call
		difficulty = getState("Difficulty"), -- inferred equivalent call
		map = getState("MapName"), -- inferred equivalent call
		wave = getState("Wave") -- inferred equivalent call
	}

	if contextTags then
		for k, item in contextTags do
			gameContextTags[k] = item
		end
	end

	return gameContextTags
end

local function triggerGameClip(p: string, rareRewardClip: string, data) -- 3 equivalent calls inferred from this helper
	return MedalClipController.TriggerClip(p, rareRewardClip, {
		duration = data.duration,
		captureDelayMs = data.captureDelayMs,
		contextTags = getGameContextTags(data.contextTags),
		cooldown = data.cooldown
	})
end

local function getLocalTeam() -- 1 equivalent call inferred from this helper
	if v5 then
		return v5.Replicator:Get("Team")
	end

	return nil
end

local function tryTriggerFinalWave()
	if v6 or not v2() then
		return
	end

	local v8 = tonumber(getState("Wave")) -- inferred equivalent call

	if not getState("FinalWave") or not v8 or v8 <= 0 or getState("GameOver") then -- inferred equivalent call
		return
	end

	v6 = triggerGameClip("tds_final_wave", "Final Wave", { -- inferred equivalent call
		duration = 30,
		captureDelayMs = 3000,
		contextTags = { event = "final_wave" },
		cooldown = 300
	})
end

local function tryTriggerMatchEnd()
	if v7 or not v3() then
		return
	end

	local state = getState("GameOver") -- inferred equivalent call
	local state2 = getState("WinningTeam") -- inferred equivalent call
	local localTeam = getLocalTeam() -- inferred equivalent call

	if not state or state2 == nil or localTeam == nil then
		return
	end

	if state2 ~= localTeam then
		v7 = true
		return
	end

	v7 = triggerGameClip("tds_match_triumph", "TDS Triumph", { -- inferred equivalent call
		duration = 45,
		captureDelayMs = 5000,
		contextTags = { event = "triumph", result = "win" },
		cooldown = 300
	})
end

local function getRewardName(p: string, data) -- 1 equivalent call inferred from this helper
	return (tostring(data.Value or data.Label or data.Tower or p))
end

local function getRareRewardClip(p: string, data)
	if type(data) ~= "table" then
		return nil, nil
	end

	local kind = tostring(data.Type or "")
	local rewardName = getRewardName(p, data) -- inferred equivalent call

	if kind == "Tower" then
		local tower = data.Tower or rewardName
		local skin = data.Skin
		local v8

		if skin then
			v8 = `{skin} {tower} Unlocked`
		else
			v8 = `{tower} Unlocked`
		end

		return v8, {
			event = "rare_reward",
			rewardType = skin and "skin" or "tower",
			reward = tower,
			skin = skin
		}
	end

	if kind == "Crate" and v[rewardName] then
		return `{rewardName} Crate Earned`, {
			event = "rare_reward",
			rewardType = "crate",
			reward = rewardName
		}
	end

	if kind == "Modifier" then
		return `{rewardName} Modifier Earned`, {
			event = "rare_reward",
			rewardType = "modifier",
			reward = rewardName
		}
	end

	return nil, nil
end

local function onPlayerStateChanged(value: string, p)
	if not v4() then
		return
	end

	local match = value:match("^(.+)Reward$")

	if not match then
		return
	end

	local rareRewardClip, contextTags = getRareRewardClip(match:gsub("_", " "), p)

	if not rareRewardClip then
		return
	end

	triggerGameClip("tds_rare_reward", rareRewardClip, { -- inferred equivalent call
		duration = 20,
		captureDelayMs = 3000,
		contextTags = contextTags,
		cooldown = 300
	})
end

local MedalGameMomentsController = {
	init = function()
		GameState.State:GetStateChangedSignal("Wave"):Connect(tryTriggerFinalWave)
		GameState.State:GetStateChangedSignal("FinalWave"):Connect(tryTriggerFinalWave)
		GameState.State:GetStateChangedSignal("GameOver"):Connect(tryTriggerMatchEnd)
		GameState.State:GetStateChangedSignal("WinningTeam"):Connect(tryTriggerMatchEnd)

		PlayerReplicator.GetLocalPlayer():andThen(function(p)
			v5 = p

			p.Replicator.Changed:Connect(onPlayerStateChanged)
			p.Replicator:GetStateChangedSignal("Team"):Connect(tryTriggerMatchEnd)

			tryTriggerMatchEnd()
		end)
	end
}

task.spawn(MedalGameMomentsController.init)
return MedalGameMomentsController