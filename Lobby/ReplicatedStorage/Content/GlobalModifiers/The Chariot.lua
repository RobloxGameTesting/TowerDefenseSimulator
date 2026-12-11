local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local LegacyMiddleware = require(ReplicatedStorage.Shared.Modules.LegacyMiddleware)

return {
	displayName = "The Chariot",
	description = "Towers gain a 10% cooldown debuff. On the last wave towers gain a 10% damage and cooldown buff.",
	icon = 114594145502572,
	rewardMultiplier = 0,
	onEnableServer = function(p, object, _)
		local TowerService = require(ServerStorage.Server.Services.Game.TowerService)

		local v = Maid.new()

		object:Mark(v)

		local function runTowers(p2)
			local v2 = p2 and 10 or 0
			local v3 = p2 and 7.5 or -10
			v:Mark(TowerService.TowerSpawnedEvent:Connect(function(object2)
				object2:Buff({
					Type = "Cooldown",
					Name = "TheChariotModifier",
					Stackable = false,
					Value = v3,
					Duration = 1e999
				})

				object2:Buff({
					Type = "Damage",
					Name = "TheChariotModifier",
					Stackable = false,
					Value = v2,
					Duration = 1e999
				})
			end))

			for _, v4 in TowerService.GetAllTowers() do
				v4:Buff({
					Type = "Cooldown",
					Name = "TheChariotModifier",
					Stackable = false,
					Value = v3,
					Duration = 1e999
				})

				v4:Buff({
					Type = "Damage",
					Name = "TheChariotModifier",
					Stackable = false,
					Value = v2,
					Duration = 1e999
				})
			end
		end

		local function cleanUpTowers()
			for _, v2 in TowerService.GetAllTowers() do
				v2:CancelBuff({ Type = "Cooldown", Name = "TheChariotModifier" })

				v2:CancelBuff({ Type = "Damage", Name = "TheChariotModifier" })
			end

			v:Sweep()
		end

		object:Mark(function()
			cleanUpTowers()
		end)

		runTowers()

		p.middleware(LegacyMiddleware:Hook(
			LegacyMiddleware.HookType.OnNextWave,
			LegacyMiddleware.Boundedness.Outbound,
			function(_, p2)
				if p2 == GameState.LastWaveNumber then
					cleanUpTowers()
					runTowers(true)
				end
			end
		))
	end
}