local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)

return {
	displayName = "Brain Rot",
	description = "Dop dop yes yes",
	icon = 16972125270,
	onEnableServer = function(p, _, _)
		local ServerGameMiddleware = require(ServerStorage.Server.Modules.ServerGameMiddleware)
		ServerGameMiddleware.MemeMode()

		p.task(task.spawn(function()
			task.wait(6)

			local GameService = require(ServerStorage.Server.Services.Game.GameService)
			local paths = GameService.LoadMap("Headache Headquarters", "Survival"):WaitForChild("Paths")
			GameService.InitializePaths(paths, Enum2.Team.Player, true)

			local EnemyService = require(ServerStorage.Server.Services.Game.EnemyService)
			local TowerService = require(ServerStorage.Server.Services.Game.TowerService)
			local UnitService = require(ServerStorage.Server.Services.Game.UnitService)

			UnitService.Clear()
			EnemyService.Clear(false)
			TowerService.RefundTowers(0)
		end))
	end
}