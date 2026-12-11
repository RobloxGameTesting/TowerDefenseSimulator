local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)
local LegacyMiddleware = require(ReplicatedStorage.Shared.Modules.LegacyMiddleware)

return {
	displayName = "Kreek Hat",
	description = "Every new enemy wears a Kreek.",
	onEnableClient = function(p, _, _)
		p.middleware(LegacyMiddleware:Hook(
			LegacyMiddleware.HookType.SpawnEnemy,
			LegacyMiddleware.Boundedness.Outbound,
			function(_, object)
				if not object then
					return nil
				end

				local kreek = ReplicatedStorage.Assets.Effects.Misc:FindFirstChild("Kreek")

				if kreek then
					object:EquipHat(kreek, true)
				end

				return object
			end
		))
	end
}