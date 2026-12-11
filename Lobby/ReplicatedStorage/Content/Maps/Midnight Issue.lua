local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local MidnightIssue = {
	Difficulty = Enum2.Difficulty.Normal,
	ImageID = 130877770537337,
	Creator = { 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 133288189147068
}
local survivalSet = { [Enum2.Gamemode.Survival] = true }
MidnightIssue.Gamemodes = survivalSet

MidnightIssue.MapType = Enum2.MapType.Standard
return MidnightIssue