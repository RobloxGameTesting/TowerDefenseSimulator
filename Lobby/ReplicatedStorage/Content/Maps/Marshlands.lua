local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local Marshlands = {
	Difficulty = Enum2.Difficulty.Normal,
	ImageID = 11432649687,
	Creator = { 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 15371290465
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
Marshlands.Gamemodes = survivalSet

Marshlands.MapType = Enum2.MapType.Standard
return Marshlands