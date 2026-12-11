local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local Data = {
	Skip = true,
	Difficulty = Enum2.Difficulty.Special,
	ImageID = 8805472,
	Creator = { 19004289 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 95300426349532
}
local set = { [Enum2.Gamemode.Survival] = true, [Enum2.Gamemode.Event] = true }
Data.Gamemodes = set

Data.MapType = Enum2.MapType.Exclusive
return Data