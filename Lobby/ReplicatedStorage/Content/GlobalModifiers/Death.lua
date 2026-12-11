local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)
local LegacyMiddleware = require(ReplicatedStorage.Shared.Modules.LegacyMiddleware)

return {
	displayName = "Death",
	description = "Enemies gain bloated and nimble. ",
	icon = 92844958251572,
	rewardMultiplier = 0.2,
	onEnableServer = function(p, _, _)
		p.middleware(LegacyMiddleware:Hook(
			LegacyMiddleware.HookType.SpawnEnemy,
			LegacyMiddleware.Boundedness.Outbound,
			function(_, p2)
				p2.StatusEffects:apply(Enum2.StatusEffect.Bloated, "innate")
				p2.StatusEffects:apply(Enum2.StatusEffect.Nimble, "innate")

				return p2
			end
		))
	end
}