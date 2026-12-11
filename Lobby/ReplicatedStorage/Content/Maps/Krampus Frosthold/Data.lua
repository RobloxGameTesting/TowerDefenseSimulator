local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local Data = {
	Difficulty = Enum2.Difficulty.Normal,
	ImageID = 11865720970,
	Creator = { 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 15547079739
}
local winterSet = { [Enum2.Gamemode.Winter] = true }
Data.Gamemodes = winterSet

Data.MapType = Enum2.MapType.Exclusive
return Data