local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local CyberCity = {
	Difficulty = Enum2.Difficulty.Normal,
	ImageID = 127890928130553,
	Creator = { 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 15371274394
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
CyberCity.Gamemodes = survivalSet

CyberCity.MapType = Enum2.MapType.Standard
return CyberCity