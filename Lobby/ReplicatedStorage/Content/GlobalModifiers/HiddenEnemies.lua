local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)
local LegacyMiddleware = require(ReplicatedStorage.Shared.Modules.LegacyMiddleware)

return {
	displayName = "Hidden Enemies",
	description = "All enemies are Hidden (after wave 5)",
	icon = 116053659618976,
	rewardMultiplier = 0.1,
	canToggle = true,
	onEnableServer = function(p, _, _)
		p.middleware(LegacyMiddleware:Hook(
			LegacyMiddleware.HookType.SpawnEnemy,
			LegacyMiddleware.Boundedness.Outbound,
			function(_, p2)
				if not p2 then
					return nil
				end

				if GameState.Wave > 5 then
					p2.StatusEffects:apply(Enum2.StatusEffect.Hidden, "innate")
				end

				return p2
			end
		))
	end
}