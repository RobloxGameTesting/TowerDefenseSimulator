local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local SorrowfulRemains = {
	Skip = true,
	Difficulty = Enum2.Difficulty.Special,
	ImageID = 0,
	Creator = {},
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 98722313513486
}
local set = { [Enum2.Gamemode.Survival] = true, [Enum2.Gamemode.Halloween2026] = true }
SorrowfulRemains.Gamemodes = set

SorrowfulRemains.MapType = Enum2.MapType.Exclusive
return SorrowfulRemains