local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)
local LegacyMiddleware = require(ReplicatedStorage.Shared.Modules.LegacyMiddleware)

return {
	displayName = "The Fool",
	description = "You have 1 HP, Gain 10% more eco from wave bounuses",
	icon = 123482208929214,
	rewardMultiplier = 0,
	onEnableServer = function(p, _, _)
		p.middleware(LegacyMiddleware:Hook(
			LegacyMiddleware.HookType.OnWaveBonus,
			LegacyMiddleware.Boundedness.Outbound,
			function(p2)
				return p2 * 1.1
			end
		))

		GameState.SetHealth(1)
	end
}