local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TowerDPS = require(ReplicatedStorage.Shared.Modules.TowerDPS)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Stats = {
		Default = {
			Upgrades = {
				{
					Image = 112894300131196,
					Stats = {
						Detections = {
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.FlyingDetection] = true
						},
						Range = 14,
						Cooldown = 0.17,
						Damage = 1
					},
					Title = "Radio Comms",
					Cost = 150
				},
				{
					Image = 101764163775608,
					Stats = { Cooldown = 0.17, Range = 17, Damage = 2 },
					Title = "Field Ops",
					Cost = 925
				},
				{
					Image = 119885038496409,
					Stats = { Range = 17, Cooldown = 0.15, Damage = 4 },
					Title = "Guerrilla Tactics",
					Cost = 2175
				},
				{
					Image = 80656272648133,
					Stats = { Range = 20, Cooldown = 0.1, Damage = 7 },
					Title = "Stealth Mercenary",
					Cost = 7500
				}
			},
			Defaults = {
				Detections = {
					[Enum2.StatusEffect.FlyingDetection] = false,
					[Enum2.StatusEffect.HiddenDetection] = false
				},
				Price = 600,
				Range = 14,
				Cooldown = 0.2,
				Damage = 1
			}
		}
	},
	Properties = {
		DPS_Display = { Default = TowerDPS.Default },
		Description = "Trained with an assault rifle, this tower deals medium damage at a fast firerate.",
		Role = Enum2.TowerRole.Offense,
		Price = { Type = Enum2.CurrencyType.Coins, Value = 800 },
		Class = Enum2.TowerType.Ground,
		SkinData = {
			["Ace Pilot"] = { Icon = 3958831177, Rarity = Enum2.SkinRarity.Rare },
			Hazmat = { Icon = 3958831177, Rarity = Enum2.SkinRarity.Common },
			John = { Icon = 3958831177, Rarity = Enum2.SkinRarity.Exclusive },
			Ghost = { Icon = 3958831177, Rarity = Enum2.SkinRarity.Event },
			Pumpkin = { Icon = 3958831177, Rarity = Enum2.SkinRarity.Event },
			Chocolatier = { Icon = 3958831177, Rarity = Enum2.SkinRarity.Uncommon },
			Ducky = { Icon = 3958831177, Rarity = Enum2.SkinRarity.Uncommon },
			Beach = { Icon = 3958831177, Rarity = Enum2.SkinRarity.Event },
			Lumberjack = { Icon = 3958831177, Rarity = Enum2.SkinRarity.Uncommon },
			Davinchi = { Icon = 3958831177, Rarity = Enum2.SkinRarity.Event },
			Arsenal = { Icon = 3958831177, Rarity = Enum2.SkinRarity.Exclusive },
			Fallen = { Icon = 18835926439, Rarity = Enum2.SkinRarity.Rare },
			["Star Spartan"] = { Icon = 76196766882530, Rarity = Enum2.SkinRarity.Rare },
			Wasteland = { Icon = 140245000984082, Rarity = Enum2.SkinRarity.Rare },
			Easter = { Icon = 86436209069316, Rarity = Enum2.SkinRarity.Rare },
			Acheron = { Icon = 114000424593798, Rarity = Enum2.SkinRarity.Uncommon },
			Undead = { Icon = 0, Rarity = Enum2.SkinRarity.Uncommon },
			SuperFan = { Icon = 120355077892330, Rarity = Enum2.SkinRarity.Exclusive },
			Pirate = { Icon = 0, Rarity = Enum2.SkinRarity.Common }
		},
		Preview = {
			FieldOfView = 60,
			TowerRotation = CFrame.Angles(0, 3.9269908169872414, 0),
			TowerOffset = Vector3.new(0, 0, 0),
			CameraOffset = CFrame.new(0, 0, 6),
			Icon = 9391813225,
			Thumbnail = 0
		},
		Height = 0,
		Category = Enum2.TowerCategory.Intermediate,
		BoundingSize = Vector3.new(0, 0, 0)
	}
}