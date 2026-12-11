local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local Data = {
	Skip = true,
	Difficulty = Enum2.Difficulty.Insane,
	ImageID = 6782967987,
	Creator = { 24799 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 133687559185051
}
local halloween2026Set = { [Enum2.Gamemode.Halloween2026] = true }
Data.Gamemodes = halloween2026Set

Data.MapType = Enum2.MapType.Exclusive
return Data