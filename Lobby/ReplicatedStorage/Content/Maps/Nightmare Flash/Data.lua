local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local Data = {
	Skip = true,
	Difficulty = Enum2.Difficulty.Special,
	ImageID = 0,
	Creator = {},
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 130705144274982
}
local set = { [Enum2.Gamemode.Survival] = true, [Enum2.Gamemode.Halloween2026] = true }
Data.Gamemodes = set

Data.MapType = Enum2.MapType.Exclusive
return Data