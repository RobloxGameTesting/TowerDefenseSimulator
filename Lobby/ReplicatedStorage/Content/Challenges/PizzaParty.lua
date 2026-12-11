local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
return {
	disabled = true,
	title = "Pizza Party",
	description = "Welcome to Wox's Pizza Party! Surely nothing could go wrong...",
	gameModifier = Enum2.GameModifier.PizzaParty,
	waveMusic = { [1] = "Party Time", [40] = "Pizza Party" },
	maps = { "Pizza Party" },
	onServerLoad = function()
		local GlobalModifierService = require(ServerStorage.Server.Services.Game.GlobalModifierService)

		local v = GlobalModifierService.compose().addModifier("PizzaParty", 0.6).addModifier("Mutation", 0.06, 0.02).addModifier(
			"LimitHealth",
			200
		).addModifier("NoDialogue").addModifier("Blood")

		if GameState.GameMode ~= "Sandbox" then
			v.addModifier("LostSouls")
		end

		return v.complete()
	end
}