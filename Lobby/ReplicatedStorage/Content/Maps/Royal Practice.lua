local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local RoyalPractice = {
	Difficulty = Enum2.Difficulty.Easy,
	ImageID = 18505775435,
	Creator = { 74201783, 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 18520290031
}
local pvpSet = { [Enum2.Gamemode.PVP] = true }
RoyalPractice.Gamemodes = pvpSet

RoyalPractice.MapType = Enum2.MapType.Standard
return RoyalPractice