local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local TowerOutskirts = {
	Difficulty = Enum2.Difficulty.Insane,
	ImageID = 6782967987,
	Creator = { 24799 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 15371247036
}
local halloweenSet = { [Enum2.Gamemode.Halloween] = true }
TowerOutskirts.Gamemodes = halloweenSet

TowerOutskirts.MapType = Enum2.MapType.Standard
return TowerOutskirts