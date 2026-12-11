local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TowerDPS = require(ReplicatedStorage.Shared.Modules.TowerDPS)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Stats = {
		Default = {
			Upgrades = {
				{
					Image = 3278746120,
					Stats = { Cooldown = 0.75, Range = 12, Damage = 1 },
					Title = "Faster Reloading",
					Cost = 50
				},
				{
					Image = 3278749117,
					Stats = {
						Detections = { [Enum2.StatusEffect.HiddenDetection] = true },
						Range = 14,
						Damage = 3,
						Cooldown = 0.75
					},
					Title = "Precise Aiming",
					Cost = 375
				},
				{
					Image = 3278741672,
					Stats = { Cooldown = 0.65, Range = 16, Damage = 8 },
					Title = "Stronger Equipment",
					Cost = 1350
				},
				{
					Image = 3279537687,
					Stats = { Range = 16, Cooldown = 0.325, Damage = 8 },
					Title = "Akimbo Handguns",
					Cost = 2200
				}
			},
			Defaults = {
				Detections = {
					[Enum2.StatusEffect.FlyingDetection] = false,
					[Enum2.StatusEffect.HiddenDetection] = false
				},
				Price = 125,
				Range = 12,
				Cooldown = 1,
				Damage = 1
			}
		},
		Golden = {
			Defaults = {
				Detections = {
					[Enum2.StatusEffect.FlyingDetection] = false,
					[Enum2.StatusEffect.HiddenDetection] = false
				},
				Price = 250,
				Range = 14,
				Cooldown = 0.75,
				Damage = 2
			},
			Upgrades = {
				{
					Image = 3032133716,
					Stats = { Range = 15, Damage = 2, Cooldown = 0.5 },
					Title = "Higher Caliber",
					Cost = 150
				},
				{
					Image = 115730014,
					Stats = {
						Range = 15,
						Cooldown = 0.5,
						Damage = 5,
						Detections = { [Enum2.StatusEffect.HiddenDetection] = true }
					},
					Title = "Precise Aiming",
					Cost = 600
				},
				{
					Image = 3278741672,
					Stats = {
						Cooldown = 1.2,
						Damage = 30,
						Range = 18,
						Detections = { [Enum2.StatusEffect.LeadDetection] = true }
					},
					Title = "Golden Deagle",
					Cost = 1800
				},
				{
					Image = 3279537687,
					Stats = { Range = 18, Cooldown = 0.6, Damage = 36 },
					Title = "Twin Sovereigns",
					Cost = 4000
				}
			}
		}
	},
	Properties = {
		DPS_Display = { Default = TowerDPS.Default },
		Description = "The starter tower of the game.",
		Role = Enum2.TowerRole.Offense,
		Price = { Type = Enum2.CurrencyType.Free, Value = 0 },
		Class = Enum2.TowerType.Ground,
		SkinData = {
			Guest = { Icon = 17571579155, Rarity = Enum2.SkinRarity.Exclusive },
			Blue = { Icon = 4863402918, Rarity = Enum2.SkinRarity.Common },
			Bunny = { Icon = 4863402726, Rarity = Enum2.SkinRarity.Event },
			Eclipse = { Icon = 4088821168, Rarity = Enum2.SkinRarity.Event },
			["Black Ops"] = { Icon = 4863403124, Rarity = Enum2.SkinRarity.Common },
			Survivor = { Icon = 4863402484, Rarity = Enum2.SkinRarity.Rare },
			Party = { Icon = 4863401994, Rarity = Enum2.SkinRarity.Exclusive },
			Green = { Icon = 4863401820, Rarity = Enum2.SkinRarity.Common },
			Golden = { Icon = 4863401634, Rarity = Enum2.SkinRarity.Golden },
			Red = { Icon = 4863402220, Rarity = Enum2.SkinRarity.Common },
			Beach = { Icon = 4863402220, Rarity = Enum2.SkinRarity.Event },
			Intern = { Icon = 4863402220, Rarity = Enum2.SkinRarity.Rare },
			["Prime Raven"] = { Icon = 4863402220, Rarity = Enum2.SkinRarity.Legendary },
			Holiday = { Icon = 4343065951, Rarity = Enum2.SkinRarity.Event },
			Valentines = { Icon = 4343065951, Rarity = Enum2.SkinRarity.Common },
			Cookie = { Icon = 4343065951, Rarity = Enum2.SkinRarity.Exclusive },
			["Frost Hunter"] = { Icon = 4343065951, Rarity = Enum2.SkinRarity.Common },
			Plushie = { Icon = 4343065951, Rarity = Enum2.SkinRarity.Exclusive },
			Ducky = { Icon = 4343065951, Rarity = Enum2.SkinRarity.Common },
			["Skull Trooper"] = { Icon = 4863402918, Rarity = Enum2.SkinRarity.Exclusive },
			Masquerade = { Icon = 4863402918, Rarity = Enum2.SkinRarity.Event },
			Valhalla = { Icon = 4863402918, Rarity = Enum2.SkinRarity.Event },
			Phantom = { Icon = 4863402918, Rarity = Enum2.SkinRarity.Uncommon },
			Toilet = { Icon = 4863402918, Rarity = Enum2.SkinRarity.Legendary },
			Fallen = { Icon = 18739982633, Rarity = Enum2.SkinRarity.Rare },
			["King of Rock"] = { Icon = 117402710044000, Rarity = Enum2.SkinRarity.Common },
			Haz3mn = { Icon = 130252324129434, Rarity = Enum2.SkinRarity.Event },
			Shark = { Icon = 89854318503673, Rarity = Enum2.SkinRarity.Uncommon },
			Banned = { Icon = 89854318503673, Rarity = Enum2.SkinRarity.Exclusive },
			Penguin = { Icon = 93624861426111, Rarity = Enum2.SkinRarity.Uncommon }
		},
		Preview = {
			FieldOfView = 60,
			TowerRotation = CFrame.Angles(0, 2.356194490192345, 0),
			TowerOffset = Vector3.new(0, 0, 0),
			CameraOffset = CFrame.new(0, 0, 6),
			Icon = 6883304439,
			Thumbnail = 0
		},
		Height = 0,
		Category = Enum2.TowerCategory.Starter,
		BoundingSize = Vector3.new(0, 0, 0),
		EvolvedTo = "EvolvedOperator",
		BuyAllLevelsProductId = 3603641854,
		Progression = { MaxLevel = 20, BaseExp = 50, GrowthRate = 1.09 }
	}
}