local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local Data = {
	Difficulty = Enum2.Difficulty.Insane,
	Creator = { 13323714 },
	ImageID = 5891351999,
	RemoveFromNormalRotation = true,
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 15371264742
}

local survivalSet = { [Enum2.Gamemode.Survival] = true }
Data.Gamemodes = survivalSet

Data.MapType = Enum2.MapType.Standard
return Data