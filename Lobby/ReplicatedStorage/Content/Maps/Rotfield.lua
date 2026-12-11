local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local Rotfield = {
	Difficulty = Enum2.Difficulty.Insane,
	ImageID = 6782967987,
	Creator = { 24799 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 15371245389
}
local halloweenSet = { [Enum2.Gamemode.Halloween] = true }
Rotfield.Gamemodes = halloweenSet

Rotfield.MapType = Enum2.MapType.Standard
return Rotfield