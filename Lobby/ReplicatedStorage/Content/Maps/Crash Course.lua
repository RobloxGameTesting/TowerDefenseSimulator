local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local CrashCourse = {
	Difficulty = Enum2.Difficulty.Easy,
	ImageID = 121299426924091,
	Creator = { 74201783, 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 18520278159
}
local pvpSet = { [Enum2.Gamemode.PVP] = true }
CrashCourse.Gamemodes = pvpSet

CrashCourse.MapType = Enum2.MapType.Standard
return CrashCourse