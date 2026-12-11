local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local PoorRecollection = {
	Skip = true,
	Difficulty = Enum2.Difficulty.Special,
	ImageID = 0,
	Creator = {},
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 101612952045074
}
local set = { [Enum2.Gamemode.Survival] = true, [Enum2.Gamemode.Halloween2026] = true }
PoorRecollection.Gamemodes = set

PoorRecollection.MapType = Enum2.MapType.Exclusive
return PoorRecollection