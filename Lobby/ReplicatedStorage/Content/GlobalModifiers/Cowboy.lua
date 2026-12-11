local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)
local LegacyMiddleware = require(ReplicatedStorage.Shared.Modules.LegacyMiddleware)

local v = { Gunslinger = true, Cavalry = true, ["Undead Miner"] = true, Husk = true }

return {
	displayName = "Cowboy",
	description = "Yeehaw!",
	icon = 10045192886,
	onEnableClient = function(p, _, _)
		p.middleware(LegacyMiddleware:Hook(
			LegacyMiddleware.HookType.SpawnEnemy,
			LegacyMiddleware.Boundedness.Outbound,
			function(_, object)
				if object and not v[object.Name] then
					object:EquipHat(ReplicatedStorage.Assets.Effects.Misc.CowboyHat, true)
				end

				return object
			end
		))
	end
}