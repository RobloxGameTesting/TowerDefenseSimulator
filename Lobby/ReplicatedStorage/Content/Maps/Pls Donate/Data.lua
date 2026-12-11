local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local Data = {
	Difficulty = Enum2.Difficulty.Event,
	ImageID = 0,
	Creator = { 55476024 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 16808705029
}
local plsDonateSet = { [Enum2.Gamemode.PlsDonate] = true }
Data.Gamemodes = plsDonateSet

Data.MapType = Enum2.MapType.Exclusive
return Data