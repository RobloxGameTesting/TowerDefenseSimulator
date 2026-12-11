local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local Data = {
	DisplayName = "Korblox Temple",
	Difficulty = Enum2.Difficulty.Event,
	ImageID = 12368754168,
	Creator = { 55476024 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 113584963705564
}
local eggHunt2025Set = { [Enum2.Gamemode.EggHunt2025] = true }
Data.Gamemodes = eggHunt2025Set

Data.MapType = Enum2.MapType.Exclusive
return Data