local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local Portland = {
	Difficulty = Enum2.Difficulty.Easy,
	ImageID = 12368759024,
	Creator = { 74201783, 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 15371297912
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
Portland.Gamemodes = survivalSet

Portland.MapType = Enum2.MapType.Standard
return Portland