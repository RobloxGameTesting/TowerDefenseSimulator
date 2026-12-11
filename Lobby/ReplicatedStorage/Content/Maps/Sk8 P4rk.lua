local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local Sk8P4rk = {
	Difficulty = Enum2.Difficulty.Normal,
	ImageID = 17563193250,
	Creator = { 16983447 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 127425084805490
}
local summer2025Set = { [Enum2.Gamemode.Summer2025] = true }
Sk8P4rk.Gamemodes = summer2025Set

Sk8P4rk.MapType = Enum2.MapType.Exclusive
return Sk8P4rk