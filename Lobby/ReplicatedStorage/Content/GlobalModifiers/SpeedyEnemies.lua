local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)
local LegacyMiddleware = require(ReplicatedStorage.Shared.Modules.LegacyMiddleware)

return {
	displayName = "Speedy Enemies",
	description = "All enemies are Nimble",
	icon = 120242518964452,
	rewardMultiplier = 0.25,
	canToggle = true,
	onEnableServer = function(p, _, _)
		p.middleware(LegacyMiddleware:Hook(
			LegacyMiddleware.HookType.SpawnEnemy,
			LegacyMiddleware.Boundedness.Outbound,
			function(_, p2)
				if not p2 then
					return nil
				end

				p2.StatusEffects:apply(Enum2.StatusEffect.Nimble, "innate")

				return p2
			end
		))
	end
}