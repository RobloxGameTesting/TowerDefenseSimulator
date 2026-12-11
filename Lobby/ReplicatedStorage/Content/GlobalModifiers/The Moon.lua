local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local LegacyMiddleware = require(ReplicatedStorage.Shared.Modules.LegacyMiddleware)

return {
	displayName = "The Moon",
	description = "Enemies all gain hidden modifier, towers gain a 10% boost to range",
	icon = 96803756919916,
	rewardMultiplier = 0,
	onEnableServer = function(p, object, _)
		local TowerService = require(ServerStorage.Server.Services.Game.TowerService)

		local v = Maid.new()

		object:Mark(v)

		local function runTowers()
			v:Mark(TowerService.TowerSpawnedEvent:Connect(function(object2)
				object2:Buff({
					Type = "Range",
					Name = "TheMoonModifier",
					Stackable = false,
					Value = 10,
					Duration = 1e999
				})
			end))

			for _, v2 in TowerService.GetAllTowers() do
				v2:Buff({
					Type = "Range",
					Name = "TheMoonModifier",
					Stackable = false,
					Value = 10,
					Duration = 1e999
				})
			end
		end

		local function cleanUpTowers()
			for _, v2 in TowerService.GetAllTowers() do
				v2:CancelBuff({ Type = "Range", Name = "TheMoonModifier" })
			end

			v:Sweep()
		end

		object:Mark(function()
			cleanUpTowers()
		end)

		runTowers()

		p.middleware(LegacyMiddleware:Hook(
			LegacyMiddleware.HookType.SpawnEnemy,
			LegacyMiddleware.Boundedness.Outbound,
			function(_, p2)
				p2.StatusEffects:apply(Enum2.StatusEffect.Hidden, "innate")
				return p2
			end
		))
	end
}