local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)
local LegacyMiddleware = require(ReplicatedStorage.Shared.Modules.LegacyMiddleware)
local Boss = {}
Boss.displayName = "Boss"
Boss.description = "All mobs spawn with a boss stat and are buffed."
Boss.rewardMultiplier = 0.4
Boss.icon = 10044911963

function Boss.onEnableServer(p, _, _)
	p.middleware(LegacyMiddleware:Hook(
		LegacyMiddleware.HookType.SpawnEnemy,
		LegacyMiddleware.Boundedness.Outbound,
		function(_, state)
			state.MaxHealth *= 2
			state.Health = state.MaxHealth

			state.Replicator:Set("MaxHealth", state.MaxHealth)
			state.Replicator:Set("Health", state.Health)

			return state
		end
	))
end

function Boss.onEnableClient(p, _, _)
	p.middleware(LegacyMiddleware:Hook(
		LegacyMiddleware.HookType.SpawnEnemy,
		LegacyMiddleware.Boundedness.Outbound,
		function(_, object)
			object:ScaleBy(1.5, 100)

			return object
		end
	))
end

return Boss