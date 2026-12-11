local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local Data = {
	Difficulty = Enum2.Difficulty.Insane,
	Creator = { 49601674 },
	ImageID = 18134568961,
	Gamemodes = 0,
	Active = false,
	Skip = true,
	MapType = 0,
	MapId = 79457846220913
}

local survivalSet = { [Enum2.Gamemode.Survival] = true }
Data.Gamemodes = survivalSet

Data.MapType = Enum2.MapType.Exclusive
return Data