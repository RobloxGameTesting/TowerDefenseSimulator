local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local WreckedBattlefieldII = {
	Difficulty = Enum2.Difficulty.Normal,
	ImageID = 18865201873,
	Creator = { 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 18847439019
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
WreckedBattlefieldII.Gamemodes = survivalSet

WreckedBattlefieldII.MapType = Enum2.MapType.Standard
return WreckedBattlefieldII