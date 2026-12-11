local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local DeadAhead = {
	Difficulty = Enum2.Difficulty.Insane,
	ImageID = 13022987071,
	Creator = { 56814266, 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 15371275331
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
DeadAhead.Gamemodes = survivalSet

DeadAhead.MapType = Enum2.MapType.Standard
return DeadAhead