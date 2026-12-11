local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)
local LegacyMiddleware = require(ReplicatedStorage.Shared.Modules.LegacyMiddleware)
local Weekend = {}
Weekend.displayName = "XP Boost"
Weekend.description = "Enjoy a boost to your earned EXP!"
Weekend.icon = 16671756946
Weekend.sandboxDisabled = true

function Weekend.flavorText()
	return `x{1 + GameState.State.WeekendMultiplier}`
end

function Weekend.onEnableServer(p, object, _, value)
	local v = value or 1

	local weekendMultiplier = GameState.WeekendMultiplier

	GameState.Replicator:Set("WeekendMultiplier", v)

	object:Mark(function()
		GameState.Replicator:Set("WeekendMultiplier", weekendMultiplier)
	end)

	p.middleware(LegacyMiddleware:Hook(
		LegacyMiddleware.HookType.OnRewardCalculated,
		LegacyMiddleware.Boundedness.Inbound,
		function(_, state)
			if state.Name == "Experience" then
				state.Multiplier += v
			end

			return state
		end
	))
end

return Weekend