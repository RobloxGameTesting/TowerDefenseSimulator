local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	disabled = true,
	title = "Polluted Wasteland II",
	description = "Strange readings have been detected in the wasteland. Investigate reports of mutated enemies!",
	gameModifier = Enum2.GameModifier.PollutedWasteland,
	maps = { "Polluted Wasteland II" },
	onServerLoad = function()
		local GlobalModifierService = require(ServerStorage.Server.Services.Game.GlobalModifierService)

		return GlobalModifierService.compose().addModifier("PollutedWasteland").addModifier("LimitHealth", 100).addModifier(
			"Mutation",
			0.05,
			0.075
		).addModifier("NoDialogue").complete()
	end,
	overwriteRewards = {
		Badges = {
			[2127670181] = function(_, p)
				return p
			end,
			[2917934873985054] = function(_, p)
				return p
			end
		}
	}
}