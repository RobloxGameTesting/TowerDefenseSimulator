local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)
local LegacyMiddleware = require(ReplicatedStorage.Shared.Modules.LegacyMiddleware)
local Small = {}
Small.displayName = "Small"
Small.description = "All mobs are small, faster, and have half health."
Small.icon = 4830003493

function Small.onEnableServer(p, _, _)
	p.middleware(LegacyMiddleware:Hook(
		LegacyMiddleware.HookType.SpawnEnemy,
		LegacyMiddleware.Boundedness.Outbound,
		function(_, object)
			object.BaseSpeed *= 2
			object.MaxHealth /= 2
			object.Health = object.MaxHealth

			object.Replicator:Set("MaxHealth", object.MaxHealth)
			object.Replicator:Set("Health", object.Health)
			object:UpdateWalkSpeed()

			return object
		end
	))
end

function Small.onEnableClient(p, _, _)
	p.middleware(LegacyMiddleware:Hook(
		LegacyMiddleware.HookType.SpawnEnemy,
		LegacyMiddleware.Boundedness.Outbound,
		function(_, object)
			object:ScaleBy(0.5, 100)

			return object
		end
	))
end

return Small