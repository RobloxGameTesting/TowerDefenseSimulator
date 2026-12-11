local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)
local LegacyMiddleware = require(ReplicatedStorage.Shared.Modules.LegacyMiddleware)

return {
	displayName = "Healthy Enemies",
	description = "All enemies are Bloated",
	icon = 81512230903222,
	rewardMultiplier = 0.3,
	canToggle = true,
	onEnableServer = function(p, _, _)
		p.middleware(LegacyMiddleware:Hook(
			LegacyMiddleware.HookType.SpawnEnemy,
			LegacyMiddleware.Boundedness.Outbound,
			function(_, p2)
				if not p2 then
					return nil
				end

				p2.StatusEffects:apply(Enum2.StatusEffect.Bloated, "innate")

				return p2
			end
		))
	end
}