local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local PollutedWastelandII = {
	Difficulty = Enum2.Difficulty.Insane,
	Creator = { 13323714 },
	ImageID = 18134724761,
	RemoveFromNormalRotation = true,
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 72410663595352
}

local survivalSet = { [Enum2.Gamemode.Survival] = true }
PollutedWastelandII.Gamemodes = survivalSet

PollutedWastelandII.MapType = Enum2.MapType.Standard
return PollutedWastelandII