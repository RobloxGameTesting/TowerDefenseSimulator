local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)
local LegacyMiddleware = require(ReplicatedStorage.Shared.Modules.LegacyMiddleware)

return {
	displayName = "Farm Banned",
	description = "Farms will not give cash.",
	icon = 135791172420130,
	onEnableServer = function(p, _, _)
		p.middleware(LegacyMiddleware:Hook(
			LegacyMiddleware.HookType.OnFarmIncome,
			LegacyMiddleware.Boundedness.Outbound,
			function(_, _): number
				return 0
			end
		))
	end
}