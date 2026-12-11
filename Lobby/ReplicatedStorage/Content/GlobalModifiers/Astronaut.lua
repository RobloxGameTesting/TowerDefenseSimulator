local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)
local LegacyMiddleware = require(ReplicatedStorage.Shared.Modules.LegacyMiddleware)

return {
	displayName = "Space Suit",
	description = "Oxygen-powered.",
	icon = 10120744749,
	onEnableClient = function(p, _, _)
		p.middleware(LegacyMiddleware:Hook(
			LegacyMiddleware.HookType.SpawnEnemy,
			LegacyMiddleware.Boundedness.Outbound,
			function(_, object)
				if not object then
					return nil
				end

				object:EquipHat(ReplicatedStorage.Assets.Effects.Misc.AstronautHelmet, true)

				return object
			end
		))
	end
}