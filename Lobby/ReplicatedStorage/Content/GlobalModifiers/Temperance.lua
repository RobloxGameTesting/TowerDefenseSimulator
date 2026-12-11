local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local ServerStorage = game:GetService("ServerStorage")

require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)

return {
	displayName = "Temperance",
	description = "Towers gain stun immunity, enemies gain mutation modifier.",
	icon = 122644825025444,
	rewardMultiplier = 0,
	onEnableServer = function(_, object, _)
		local GlobalModifierService = require(ServerStorage.Server.Services.Game.GlobalModifierService)

		local TowerService = require(ServerStorage.Server.Services.Game.TowerService)

		local v = Maid.new()

		object:Mark(v)

		local function runTowers()
			v:Mark(TowerService.TowerSpawnedEvent:Connect(function(p)
				p.StatusEffects:apply(Enum2.StatusEffect.StunImmune, "Temperance")
			end))

			for _, v2 in TowerService.GetAllTowers() do
				v2.StatusEffects:apply(Enum2.StatusEffect.StunImmune, "Temperance")
			end
		end

		local function cleanUpTowers()
			for _, v2 in TowerService.GetAllTowers() do
				v2.StatusEffects:removeBySource(Enum2.StatusEffect.StunImmune, "Temperance")
				v2:RefreshStats()
			end

			v:Sweep()
		end

		object:Mark(function()
			cleanUpTowers()
			GlobalModifierService.setModifierEnabled("Mutation", false)
		end)

		runTowers()
		GlobalModifierService.toggleModifier("Mutation", 0.025, 0.025)
	end
}