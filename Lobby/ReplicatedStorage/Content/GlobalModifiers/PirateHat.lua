local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)
local LegacyMiddleware = require(ReplicatedStorage.Shared.Modules.LegacyMiddleware)

return {
	displayName = "Talk Like a Pirate Day",
	description = "Arrr!",
	icon = 10045192886,
	onEnableClient = function(p, _, _)
		p.middleware(LegacyMiddleware:Hook(
			LegacyMiddleware.HookType.SpawnEnemy,
			LegacyMiddleware.Boundedness.Outbound,
			function(_, object)
				if not object then
					return nil
				end

				object:EquipHat(ReplicatedStorage.Assets.Effects.Misc.PirateHat, true)

				return object
			end
		))
	end
}