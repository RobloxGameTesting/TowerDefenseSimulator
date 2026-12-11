local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)
local LegacyMiddleware = require(ReplicatedStorage.Shared.Modules.LegacyMiddleware)

local nameSet = {}
local v = false

return {
	displayName = "Legacy",
	description = "Replaces enemies with legacy variants.",
	icon = 17113206952,
	onEnableServer = function(p, _, _)
		p.middleware(LegacyMiddleware:Hook(
			LegacyMiddleware.HookType.ManagerCreatedEnemy,
			LegacyMiddleware.Boundedness.Inbound,
			function(_, p2, p3, p4, p5, p6, p7, p8, p9)
				if not v then
					for _, child in ReplicatedStorage.Assets.Enemies:GetChildren() do
						nameSet[child.Name] = true
					end

					v = true
				end

				local formatted = `{p2} Legacy`

				if nameSet[formatted] then
					return formatted, p3, p4, p5, p6, p7, p8, p9
				end

				return p2, p3, p4, p5, p6, p7, p8, p9
			end
		))
	end
}