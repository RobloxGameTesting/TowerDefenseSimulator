local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)

return {
	displayName = "Endless Mode",
	description = "Enemies will continuously spawn",
	icon = 93424071036499,
	sandboxDisabled = true,
	onEnableServer = function(_, object, _, p, p2)
		local EndlessService = require(ServerStorage.Server.Services.Game.EndlessService)

		object:Mark(EndlessService.start(p, p2))
	end
}