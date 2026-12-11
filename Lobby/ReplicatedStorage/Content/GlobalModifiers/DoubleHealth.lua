local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)
local LegacyMiddleware = require(ReplicatedStorage.Shared.Modules.LegacyMiddleware)
local DoubleHealth = {}
DoubleHealth.displayName = "Double Health"
DoubleHealth.description = "All enemies have double health."
DoubleHealth.icon = 1565113310

function DoubleHealth.onEnableServer(p, _, _)
	p.middleware(LegacyMiddleware:Hook(
		LegacyMiddleware.HookType.SpawnEnemy,
		LegacyMiddleware.Boundedness.Outbound,
		function(_, state)
			state.MaxHealth *= 2
			state.Health = state.MaxHealth

			if state.StatusEffects:has(Enum2.StatusEffect.Bloated) then
				state.MaxHealth *= 2
				state.Health = state.MaxHealth
			end

			state.Replicator:Set("MaxHealth", state.MaxHealth)
			state.Replicator:Set("Health", state.Health)

			return state
		end
	))
end
function DoubleHealth.onEnableClient(p, _, _)
	p.middleware(LegacyMiddleware:Hook(
		LegacyMiddleware.HookType.SpawnEnemy,
		LegacyMiddleware.Boundedness.Outbound,
		function(_, instance)
			if not instance then
				return nil
			end

			local clone = ReplicatedStorage.Assets.Effects.Misc.Health.HealthParticle:Clone()
			clone.Parent = instance.PrimaryPart

			return instance
		end
	))
end

return DoubleHealth