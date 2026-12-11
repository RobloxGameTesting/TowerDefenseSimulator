local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local AutumnFalling = {
	Difficulty = Enum2.Difficulty.Easy,
	ImageID = 11432645902,
	Creator = { 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 15371264204
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
AutumnFalling.Gamemodes = survivalSet

AutumnFalling.MapType = Enum2.MapType.Standard
return AutumnFalling