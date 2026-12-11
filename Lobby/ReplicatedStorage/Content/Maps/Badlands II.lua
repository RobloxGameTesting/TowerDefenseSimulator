local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local BadlandsII = {
	Difficulty = Enum2.Difficulty.Insane,
	Creator = { 13323714 },
	ImageID = 18134568961,
	RemoveFromNormalRotation = true,
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 15371265132
}

local specialSet = { [Enum2.Gamemode.Special] = true }
BadlandsII.Gamemodes = specialSet

BadlandsII.MapType = Enum2.MapType.Standard
return BadlandsII