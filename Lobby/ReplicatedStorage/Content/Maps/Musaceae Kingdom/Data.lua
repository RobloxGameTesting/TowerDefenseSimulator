local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local Data = {
	Difficulty = Enum2.Difficulty.Insane,
	ImageID = 13692380916,
	Creator = { 389170208, 482042284 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 15371293188
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
Data.Gamemodes = survivalSet

Data.MapType = Enum2.MapType.Community
return Data