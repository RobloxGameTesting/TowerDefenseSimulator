local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Description = "A deluxe skincrate used to unbox the highest quality skins.",
	Animation = 97489603937502,
	MasterSound = 72726963923739,
	MusicName = "Deluxe Crate",
	Category = Enum2.CrateCategory.Robux,
	Rarity = Enum2.SkinRarity.Legendary,
	Daily = {
		CurrencyType = Enum2.CurrencyType.Robux,
		Prices = {
			Rarities = {
				[Enum2.SkinRarity.Common] = 1346914696,
				[Enum2.SkinRarity.Uncommon] = 1346914737,
				[Enum2.SkinRarity.Rare] = 1346914768,
				[Enum2.SkinRarity.Legendary] = 1346914794
			},
			Skins = {
				["Brawler/Loader"] = 3738807935,
				["Commander/Patriotic"] = 3738807937,
				["Mercenary Base/Liberator"] = 3738807940,
				["Electroshocker/Classic"] = 3738807941,
				["Minigunner/Trucker"] = 3738807945,
				["DJ Booth/Neon Rave"] = 3738807947,
				["Ranger/Gun Gale"] = 3738807949,
				["Accelerator/Mage"] = 3738807956,
				["Necromancer/Mage"] = 3738807962,
				["Commander/Maid"] = 3738807963,
				["Farm/Tycoon"] = 3738807967,
				["Cowboy/Retired"] = 3738807972,
				["Cowboy/Noir"] = 3738807976,
				["Cowboy/Cyberpunk"] = 3738807978,
				["Militant/Ace Pilot"] = 3738807983,
				["Crook Boss/Soviet"] = 3738807989,
				["DJ Booth/Neko"] = 3738807991,
				["Commander/Neko"] = 3738807998,
				["Archer/Huntsman"] = 3738808000,
				["Gladiator/Galactic"] = 3738808005,
				["Warden/Galactic"] = 3738808011,
				["Cowboy/Bounty Hunter"] = 3738808015,
				["Farm/Crypto"] = 3738808019,
				["Engineer/Mechanic"] = 3738808024,
				["Soldier/Grand Theft"] = 3738808031,
				["Crook Boss/SteamPunk"] = 3738808032,
				["Accelerator/Speaker Titan"] = 3738808035,
				["Electroshocker/TeeVee"] = 3738808043,
				["Gladiator/Cameraman"] = 3738808048,
				["Mortar/Baseball"] = 3738808055,
				["Military Base/Cyber"] = 3738808269
			}
		}
	},
	Price = { Type = Enum2.CurrencyType.Robux, Id = 1110639180, Value = 200 },
	Preview = {
		Time = 1.15,
		CameraOffset = CFrame.new(0, 0, 0),
		FieldOfView = 50,
		Icon = 5853271555,
		CrateRotation = CFrame.Angles(0, 0, 0)
	},
	Contents = {
		Loader = { "Brawler" },
		Patriotic = { "Commander" },
		Liberator = { "Mercenary Base" },
		Classic = { "Electroshocker" },
		Trucker = { "Minigunner" },
		["Neon Rave"] = { "DJ Booth" },
		["Gun Gale"] = { "Ranger" },
		Mage = { "Accelerator", "Necromancer" },
		Maid = { "Commander" },
		Tycoon = { "Farm" },
		Retired = { "Cowboy" },
		Noir = { "Cowboy" },
		Cyberpunk = { "Cowboy" },
		["Ace Pilot"] = { "Militant" },
		Soviet = { "Crook Boss" },
		Neko = { "DJ Booth", "Commander" },
		Huntsman = { "Archer" },
		Galactic = { "Gladiator", "Warden" },
		["Bounty Hunter"] = { "Cowboy" },
		Crypto = { "Farm" },
		Mechanic = { "Engineer" },
		["Grand Theft"] = { "Soldier" },
		SteamPunk = { "Crook Boss" },
		["Speaker Titan"] = { "Accelerator" },
		TeeVee = { "Electroshocker" },
		Cameraman = { "Gladiator" },
		Baseball = { "Mortar" },
		Cyber = { "Military Base" }
	},
	Sounds = { Drop = 5446304208, Open = 5446304444, Hatch = 4887735649, Lift = 4887735881 }
}