local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
require(ReplicatedStorage.Shared.Modules.LegacyMiddleware)

return {
	displayName = "The Star",
	description = "Towers have 5% less range and slower attack cooldown. Players have their total tower limit increased by 10",
	icon = 73064828913494,
	rewardMultiplier = 0,
	onEnableServer = function(_, object, _)
		local TowerService = require(ServerStorage.Server.Services.Game.TowerService)

		local v = Maid.new()

		object:Mark(v)

		local function runTowers(_)
			local function addDebuff(object2)
				object2:Buff({
					Type = "Range",
					Name = "TheStarModifier",
					Stackable = false,
					Value = -5
				})

				object2:Buff({
					Type = "Cooldown",
					Name = "TheStarModifier",
					Stackable = false,
					Value = -5,
					Duration = 1e999
				})
			end

			v:Mark(TowerService.TowerSpawnedEvent:Connect(function(p)
				addDebuff(p)
			end))

			for _, v2 in TowerService.GetAllTowers() do
				addDebuff(v2)
			end
		end

		local function cleanUpTowers()
			for _, v2 in TowerService.GetAllTowers() do
				v2:CancelBuff({ Type = "Range", Name = "TheStarModifier" })

				v2:CancelBuff({ Type = "Cooldown", Name = "TheStarModifier" })
			end

			v:Sweep()
		end

		object:Mark(function()
			cleanUpTowers()
		end)

		runTowers()
	end
}