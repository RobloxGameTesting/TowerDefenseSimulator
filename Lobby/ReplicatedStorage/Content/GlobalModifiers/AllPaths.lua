local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)
local LegacyMiddleware = require(ReplicatedStorage.Shared.Modules.LegacyMiddleware)

local v = {
	Gunslinger = true,
	["Fallen King"] = true,
	["Nuclear Monster"] = true,
	["Void Reaver"] = true,
	["Molten Boss"] = true,
	["Grave Digger"] = true,
	Cavalry = true,
	Warden = true,
	Krampus = true,
	Gatekeeper = true,
	["Ripped Elf"] = true,
	Imposter = true,
	["Patient Zero"] = true,
	Drakobloxxer = true,
	Conserver = true,
	Titus = true,
	["Hazem Boss"] = true,
	Brute = true,
	["Fallen Swordmaster"] = true,
	["Molten Warlord"] = true,
	["Frost Spirit"] = true,
	["Ducky D00M 3"] = true
}

return {
	displayName = "All Paths",
	description = "Enemies spawn on all paths.",
	rewardMultiplier = 0.1,
	icon = 10983083186,
	onEnableServer = function(p, _, _)
		p.middleware(LegacyMiddleware:Hook(
			LegacyMiddleware.HookType.EnemyRequestSpawn,
			LegacyMiddleware.Boundedness.Inbound,
			function(_, p2)
				local clone = table.clone(p2)

				if not (clone.PathName or v[clone.Name]) then
					clone.SpawnAll = true
				end

				return clone
			end
		))
	end
}