local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)

return {
	displayName = "Justice",
	description = "Towers gain a 10% damage boost when the player has 25% of their total health left",
	icon = 135767587224524,
	rewardMultiplier = 0,
	onEnableServer = function(_, object, _)
		local TowerService = require(ServerStorage.Server.Services.Game.TowerService)

		local v = Maid.new()

		object:Mark(v)

		local function runTowers()
			v:Mark(TowerService.TowerSpawnedEvent:Connect(function(object2)
				object2:Buff({
					Type = "Damage",
					Name = "JusticeModifier",
					Stackable = false,
					Value = 10,
					Duration = 1e999
				})
			end))

			for _, v2 in TowerService.GetAllTowers() do
				v2:Buff({
					Type = "Damage",
					Name = "JusticeModifier",
					Stackable = false,
					Value = 10,
					Duration = 1e999
				})
			end
		end

		local function cleanUpTowers()
			for _, v2 in TowerService.GetAllTowers() do
				v2:CancelBuff({ Type = "Damage", Name = "JusticeModifier" })
			end

			v:Sweep()
		end

		object:Mark(GameState.Replicator:GetStateChangedSignal("HealthPerTeam"):Connect(function(p)
			local v2 = p[Enum2.Team.Player]
			local current = v2 and v2.Current or 0
			local v3 = math.max(4, v2 and v2.Max or 0)

			if v3 > 0 and current / v3 <= 0.25 then
				runTowers()
			else
				cleanUpTowers()
			end
		end))
	end
}