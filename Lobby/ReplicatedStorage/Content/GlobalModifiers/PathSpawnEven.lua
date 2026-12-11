local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)
local LegacyMiddleware = require(ReplicatedStorage.Shared.Modules.LegacyMiddleware)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

return {
	displayName = "Path Spawn Even",
	description = "Enemies spawn on 1 of each path.",
	rewardMultiplier = 0,
	icon = 10983083186,
	onEnableServer = function(p, _, _)
		local pathName = 1

		p.middleware(LegacyMiddleware:Hook(
			LegacyMiddleware.HookType.ManagerCreatedEnemy,
			LegacyMiddleware.Boundedness.Inbound,
			function(_, p2, p3, p4, p5, p6, p7, p8, options)
				options = options or {}

				options.PathName = pathName

				pathName += 1

				local pathNames = p.getPathNames()

				if tbl.count(pathNames[Enum2.Team.Player]) < pathName then
					pathName = 1
				end

				return p2, p3, p4, p5, p6, p7, p8, options
			end
		))
	end
}