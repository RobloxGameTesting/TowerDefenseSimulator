local ReplicatedStorage = game:GetService("ReplicatedStorage")
require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)
local LegacyMiddleware = require(ReplicatedStorage.Shared.Modules.LegacyMiddleware)

return {
	displayName = "The Tower",
	description = "Debuffs applied to towers last 50% longer, debuffs applied from towers have a 10% longer duration.",
	icon = 118511436642503,
	rewardMultiplier = 0,
	onEnableServer = function(p, _, _)
		p.middleware(LegacyMiddleware:Hook(
			LegacyMiddleware.HookType.OnDebuffCreated,
			LegacyMiddleware.Boundedness.Inbound,
			function(p2)
				p2.Duration *= 1.5
			end
		))

		p.middleware(LegacyMiddleware:Hook(
			LegacyMiddleware.HookType.OnBuffCreated,
			LegacyMiddleware.Boundedness.Inbound,
			function(p2)
				if p2.Duration then
					p2.Duration *= 1.1
				end
			end
		))
	end
}