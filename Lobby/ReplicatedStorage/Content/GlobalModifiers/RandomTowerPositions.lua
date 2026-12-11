local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)
local Sift = require(ReplicatedStorage.Packages.Sift)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

return {
	displayName = "Random Tower Positions",
	description = "Existing tower positions randomized.",
	icon = 75665061838625,
	onEnableServer = function(_, _, callback)
		if RunService:IsClient() then
			return
		end

		local TowerService = require(ServerStorage.Server.Services.Game.TowerService)

		local towers = TowerService.GetTowers()
		local positions = {}

		for _, tower in towers do
			table.insert(positions, tower.Position)
		end

		if #positions < 2 then
			return
		end

		local shuffled = Sift.Array.shuffle(positions)
		local v = 1

		for _, tower in towers do
			TowerService.RepositionTower(tower, shuffled[v] or tower.Position)

			v += 1
		end

		TimescaleUtilities.Delay(5, function()
			callback()
		end)
	end
}