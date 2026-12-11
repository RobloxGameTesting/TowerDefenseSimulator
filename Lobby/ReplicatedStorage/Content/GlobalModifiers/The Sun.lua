local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local ServerStorage = game:GetService("ServerStorage")

require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local LegacyMiddleware = require(ReplicatedStorage.Shared.Modules.LegacyMiddleware)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

return {
	displayName = "The Sun",
	description = "Enemies gain stun, freeze, fire immunities. Towers gain access to all detections at the start of the wave.",
	icon = 73052418180108,
	rewardMultiplier = 0,
	onEnableServer = function(p, object, _)
		local TowerService = require(ServerStorage.Server.Services.Game.TowerService)

		local v = Maid.new()

		object:Mark(v)

		local v2 = { "HiddenDetection", "LeadDetection", "FlyingDetection" }

		local v3 = {}

		local function timeOut(object2, p2) -- 2 equivalent calls inferred from this helper
			v3[object2][p2] = TimescaleUtilities.Delay(300, function()
				if v3[object2] then
					v3[object2][p2] = nil
					object2.StatusEffects:removeBySource(p2, "TheSun")
					object2:RefreshStats()
				end
			end)
		end

		local function grantAllBuffs(object2)
			if not v3[object2] then
				v3[object2] = {}
			end

			for _, v4 in v2 do
				if v3[object2][v4] then
					task.cancel(v3[object2][v4])

					object2.StatusEffects:apply(v4, "TheSun", 300)
					timeOut(object2, v4) -- inferred equivalent call
				elseif not (object2.StatusEffects:hasBySource(v4, "TheSun") or v3[object2][v4]) then
					object2.StatusEffects:apply(v4, "TheSun", 300)
					timeOut(object2, v4) -- inferred equivalent call
				end
			end
		end

		local function run(_) -- 1 equivalent call inferred from this helper
			for _, v4 in TowerService.GetAllTowers() do
				grantAllBuffs(v4)
			end
		end

		local function cleanUpTowers()
			for k, v4 in v3 do
				for k2, v5 in v4 do
					task.cancel(v5)
					k.StatusEffects:removeBySource(k2, "TheSun")
				end

				k:RefreshStats()
				v3[k] = nil
			end

			v:Sweep()
		end

		object:Mark(function()
			cleanUpTowers()
		end)

		p.middleware(LegacyMiddleware:Hook(
			LegacyMiddleware.HookType.OnNextWave,
			LegacyMiddleware.Boundedness.Outbound,
			function(_, _)
				run() -- inferred equivalent call
			end
		))

		p.middleware(LegacyMiddleware:Hook(
			LegacyMiddleware.HookType.SpawnEnemy,
			LegacyMiddleware.Boundedness.Outbound,
			function(_, p2)
				p2.StatusEffects:apply(Enum2.StatusEffect.FreezeImmune, "innate")
				p2.StatusEffects:apply(Enum2.StatusEffect.FireImmune, "innate")
				p2.StatusEffects:apply(Enum2.StatusEffect.StunImmune, "innate")

				return p2
			end
		))
	end
}