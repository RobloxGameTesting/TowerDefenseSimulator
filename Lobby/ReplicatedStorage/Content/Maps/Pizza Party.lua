local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local PizzaParty = {
	Difficulty = Enum2.Difficulty.Insane,
	Creator = { 13323714 },
	ImageID = 18134711615,
	RemoveFromNormalRotation = true,
	Gamemodes = 0,
	Active = false,
	MapType = 0,
	MapId = 140235565619141
}

local specialSet = { [Enum2.Gamemode.Special] = true }
PizzaParty.Gamemodes = specialSet

PizzaParty.MapType = Enum2.MapType.Standard
return PizzaParty