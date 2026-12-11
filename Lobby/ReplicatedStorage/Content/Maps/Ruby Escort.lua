local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local RubyEscort = {
	Difficulty = Enum2.Difficulty.Normal,
	ImageID = 10794313867,
	Creator = { 1455286846, 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 15371299874
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
RubyEscort.Gamemodes = survivalSet

RubyEscort.MapType = Enum2.MapType.Standard
return RubyEscort