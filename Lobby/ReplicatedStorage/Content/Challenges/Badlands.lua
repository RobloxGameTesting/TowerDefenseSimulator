local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	disabled = true,
	title = "Badlands II",
	description = "Face off against the Gunslinger and his gang of desperados in the Badlands!",
	gameModifier = Enum2.GameModifier.BadlandsEnemies,
	waveMusic = { [1] = "Badlands", [40] = "Saloon" },
	maps = { "Badlands II" },
	onServerLoad = function()
		local GlobalModifierService = require(ServerStorage.Server.Services.Game.GlobalModifierService)

		return GlobalModifierService.compose().addModifier("Cowboy").addModifier("LimitHealth", 200).addModifier("AllPaths").addModifier(
			"Mutation",
			0.05,
			0.04
		).addModifier("NoDialogue").complete()
	end,
	overwriteRewards = {
		Badges = {
			[2128794382] = function(_, p)
				return p
			end,
			[2128794398] = function(_, p, p2)
				return p and p2.duration <= 960
			end
		}
	}
}