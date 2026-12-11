local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local Nether = {
	Difficulty = Enum2.Difficulty.Normal,
	ImageID = 5618704003,
	Creator = { 178596165 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 15371294237
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
Nether.Gamemodes = survivalSet

Nether.MapType = Enum2.MapType.Standard
return Nether