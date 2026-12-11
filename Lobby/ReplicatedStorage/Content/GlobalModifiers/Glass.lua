local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)
local LegacyMiddleware = require(ReplicatedStorage.Shared.Modules.LegacyMiddleware)

return {
	displayName = "Glass",
	description = "You have 1 HP.",
	icon = 131044068065382,
	rewardMultiplier = 0.05,
	canToggle = true,
	onEnableServer = function(p, _, _)
		p.middleware(LegacyMiddleware:Hook(
			LegacyMiddleware.HookType.OnMapHealthCalculated,
			LegacyMiddleware.Boundedness.Outbound,
			function(_, ...)
				ReplicatedStorage.State.Health.Max.Value = 1
				ReplicatedStorage.State.Health.Current.Value = 1

				return ...
			end
		))
	end
}