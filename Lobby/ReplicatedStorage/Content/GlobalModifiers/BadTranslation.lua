local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)
local LegacyMiddleware = require(ReplicatedStorage.Shared.Modules.LegacyMiddleware)

return {
	displayName = "Translated",
	description = "Questionable translations.",
	icon = 35395285,
	onEnableServer = function(p, _, _)
		local MiddlewareTranslations = require(ServerStorage.Server.Modules.ServerMiddlewareMeta.MiddlewareTranslations)

		p.middleware(LegacyMiddleware:Hook(
			LegacyMiddleware.HookType.OnDialogue,
			LegacyMiddleware.Boundedness.Inbound,
			function(_, items)
				for _, item in pairs(items) do
					item.Text = MiddlewareTranslations.Pirate[item.Text] and MiddlewareTranslations.Pirate[item.Text]
						or item.Text
				end

				return items
			end
		))
	end
}