local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local ClassicRobloxPart1 = {}
ClassicRobloxPart1.disabled = true

function ClassicRobloxPart1.onServerLoad()
	local GlobalModifierService = require(ServerStorage.Server.Services.Game.GlobalModifierService)

	return GlobalModifierService.compose().addModifier("ClassicOof").addModifier("ClassicDeath").complete()
end

function ClassicRobloxPart1.WaveCash(p)
	return math.pow(p * 850, 0.99) + 100
end

ClassicRobloxPart1.startingCash = 900
ClassicRobloxPart1.consumablesDisabled = true
ClassicRobloxPart1.title = "Portal to the Past"
ClassicRobloxPart1.description = "Challenge 1 of the Roblox Classic event. Loadouts are premade, map is Candy Cane Lane, and is 12 waves"
ClassicRobloxPart1.maps = { "Classic Candy Cane Lane" }
ClassicRobloxPart1.waveMusic = { [1] = "Egg Hunt 2024", [12] = "Grave Buster" }

ClassicRobloxPart1.enemyReplaceHealthList = {
	Normal = 4,
	Slow = 14,
	Slime = 50,
	Speedy = 4,
	["Normal Boss"] = 160,
	Breaker = 8,
	Hidden = 12,
	Breaker2 = 15,
	Breaker3 = 75,
	Breaker4 = 140,
	Necromancer = 250,
	["Slow Boss"] = 800,
	["Redcliff Traitor"] = 400,
	["Grave Digger"] = 8000
}

ClassicRobloxPart1.gameModifier = Enum2.GameModifier.ClassicRoblox
ClassicRobloxPart1.overwriteRewards = {
	Badges = {
		[2691674266315358] = function(_, p)
			return p
		end
	},
	BadgeIcons = {
		[17577567446] = { Label = "Token", BadgeId = 2691674266315358 }
	}
}

ClassicRobloxPart1.overrideLoadout = {
	Scout = { Skin = "Default", GoldenPerks = false, Order = 1 },
	Sniper = { Skin = "Default", GoldenPerks = false, Order = 2 },
	Demoman = { Skin = "Default", GoldenPerks = false, Order = 3 },
	Soldier = { Skin = "Default", GoldenPerks = false, Order = 4 },
	Paintballer = { Skin = "Default", GoldenPerks = false, Order = 5 }
}
return ClassicRobloxPart1