local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local Data = {
	Difficulty = Enum2.Difficulty.Event,
	ImageID = 0,
	Creator = { 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 122011963020861
}
local christmas2025Set = { [Enum2.Gamemode.Christmas2025] = true }
Data.Gamemodes = christmas2025Set

Data.MapType = Enum2.MapType.Exclusive
return Data