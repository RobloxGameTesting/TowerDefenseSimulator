local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local Data = {
	Difficulty = Enum2.Difficulty.Event,
	ImageID = 12368754168,
	Creator = { 55476024 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 16638928701
}
local eggHunt2024Set = { [Enum2.Gamemode.EggHunt2024] = true }
Data.Gamemodes = eggHunt2024Set

Data.MapType = Enum2.MapType.Exclusive
return Data