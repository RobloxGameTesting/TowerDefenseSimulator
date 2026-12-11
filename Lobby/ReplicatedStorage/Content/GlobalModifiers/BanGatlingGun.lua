local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)

local TagReplicator = require(ReplicatedStorage.Client.Modules.TagReplicator)

return {
	displayName = "Gatling Gun Banned",
	description = "Gatling Gun is not allowed.",
	icon = 108137113182163,
	onEnableServer = function(_, object, _)
		local TowerService = require(ServerStorage.Server.Services.Game.TowerService)

		TagReplicator.getReplicatorEntityFromFolder(ReplicatedStorage:WaitForChild("Modifiers")):Set(
			Enum2.GameModifier.BanGatlingGun,
			true
		)
		TowerService.BanTower("Gatling Gun")

		object:Mark(function()
			TowerService.UnbanTower("Gatling Gun")
		end)
	end
}