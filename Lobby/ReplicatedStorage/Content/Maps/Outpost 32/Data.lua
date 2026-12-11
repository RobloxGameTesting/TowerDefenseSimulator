local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local Data = {
	Difficulty = Enum2.Difficulty.Normal,
	ImageID = 11865720970,
	Creator = { 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 115909522758798
}
local frostInvasionSet = { [Enum2.Gamemode.FrostInvasion] = true }
Data.Gamemodes = frostInvasionSet

Data.MapType = Enum2.MapType.Exclusive
return Data