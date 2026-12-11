local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local Data = {
	Skip = true,
	Difficulty = Enum2.Difficulty.Special,
	ImageID = 5205790785,
	Creator = { 19004289 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 16637775737,
	StarRequirements = 0
}
local set = {
	[Enum2.Gamemode.Survival] = true,
	[Enum2.Gamemode.Event] = true,
	[Enum2.Gamemode.Halloween2026] = true
}
Data.Gamemodes = set

Data.MapType = Enum2.MapType.Exclusive

Data.StarRequirements = { Time = 20, HealthPercentage = 0.99 }
return Data