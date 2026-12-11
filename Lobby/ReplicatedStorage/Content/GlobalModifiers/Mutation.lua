local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)
local LegacyMiddleware = require(ReplicatedStorage.Shared.Modules.LegacyMiddleware)

return {
	displayName = "Mutation",
	description = "Mobs will gain more HP per wave after being introduced.",
	icon = 10046408505,
	rewardMultiplier = 0.2,
	onEnableServer = function(p, _, _, value, value2)
		local v = value or 0.05
		local v2 = value2 or 0.02
		local v3 = 1

		local v4 = {}

		p.middleware(LegacyMiddleware:Hook(
			LegacyMiddleware.HookType.SpawnEnemy,
			LegacyMiddleware.Boundedness.Outbound,
			function(_, state)
				local v5 = tonumber(GameState.Wave)

				if v5 then
					v3 = v5
				else
					v5 = v3
				end

				local name = state.Name

				if not v4[name] then
					v4[name] = v5
				end

				local v6 = math.round((v5 - v4[name]) * (state.MaxHealth * v + (GameState.PlayerCount - 1) * v2))

				if not state.HealthShield then
					state.HealthShield = 0
					state.MaxShield = 0
				end

				state.HealthShield += v6
				state.MaxShield += v6

				state.Replicator:Set("Shield", state.HealthShield)
				state.Replicator:Set("MaxShield", state.MaxShield)

				return state
			end
		))
	end
}