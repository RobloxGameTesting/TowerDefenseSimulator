local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local ConcreteCarrion = {
	Difficulty = Enum2.Difficulty.Easy,
	ImageID = 18505777497,
	Creator = { 74201783, 13323714 },
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 18520287672
}
local pvpSet = { [Enum2.Gamemode.PVP] = true }
ConcreteCarrion.Gamemodes = pvpSet

ConcreteCarrion.MapType = Enum2.MapType.Standard
return ConcreteCarrion