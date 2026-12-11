local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local ForgettenDocks = {
	Difficulty = Enum2.Difficulty.Hard,
	ImageID = 11432647488,
	Creator = { 118606431 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 15371283453
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
ForgettenDocks.Gamemodes = survivalSet

ForgettenDocks.MapType = Enum2.MapType.Standard
return ForgettenDocks