local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)
local LegacyMiddleware = require(ReplicatedStorage.Shared.Modules.LegacyMiddleware)
local LimitHealth = {}
LimitHealth.displayName = "HP Locked"
LimitHealth.description = "Base health is capped."
LimitHealth.icon = 10045657037

function LimitHealth.rewardMultiplier(): number
	if GameState.GameMode == "Halloween2024" or GameState.GameMode == "PlsDonate" then
		return 0
	end

	return 0.2
end

LimitHealth.sandboxDisabled = true

function LimitHealth.onEnableServer(p, _, _, value)
	local v = value or 100
	p.middleware(LegacyMiddleware:Hook(
		LegacyMiddleware.HookType.OnMapHealthCalculated,
		LegacyMiddleware.Boundedness.Outbound,
		function(_, ...)
			ReplicatedStorage.State.Health.Max.Value = v
			ReplicatedStorage.State.Health.Current.Value = v

			return ...
		end
	))
end

return LimitHealth