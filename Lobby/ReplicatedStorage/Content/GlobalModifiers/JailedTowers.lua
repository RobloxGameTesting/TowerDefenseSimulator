local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)
local LegacyMiddleware = require(ReplicatedStorage.Shared.Modules.LegacyMiddleware)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

return {
	displayName = "Jailed Towers",
	description = "Every wave a new tower from your loadout is disabled",
	icon = 108282173055832,
	rewardMultiplier = 0.2,
	canToggle = true,
	onEnableServer = function(p, _, _)
		local TowerService = require(ServerStorage.Server.Services.Game.TowerService)

		local function onNextWave(_, p2)
			if p2 <= 5 then
				return p2
			end

			for _, v in Players:GetPlayers() do
				local allTowersByPlayer = TowerService.getAllTowersByPlayer(v)
				local v2 = {}
				local name = nil

				for _, allTower in allTowersByPlayer do
					if not tbl.find(v2, allTower.Name) then
						tbl.insert(v2, allTower.Name)
					end

					if not allTower.StatusEffects:has(Enum2.StatusEffect.Jailed) then
						continue
					end

					name = allTower.Name
					allTower.StatusEffects:remove(Enum2.StatusEffect.Jailed)
				end

				if name then
					tbl.remove(v2, tbl.find(v2, name))
				end

				tbl.shuffle(v2)

				local v3 = v2[1]

				for _, allTower in allTowersByPlayer do
					if allTower.Name == v3 then
						allTower.StatusEffects:apply(Enum2.StatusEffect.Jailed, "JailedTowers")
					end
				end
			end

			return p2
		end

		p.middleware(LegacyMiddleware:Hook(
			LegacyMiddleware.HookType.OnNextWave,
			LegacyMiddleware.Boundedness.Outbound,
			onNextWave
		))
	end
}