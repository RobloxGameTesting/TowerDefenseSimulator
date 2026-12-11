local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TowerDPS = require(ReplicatedStorage.Shared.Modules.TowerDPS)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Stats = {
		Default = {
			Upgrades = {
				{
					Image = 3278746120,
					Stats = { Cooldown = 0.9, Range = 15, Damage = 4 },
					Title = "Faster Reloading",
					Cost = 100
				},
				{
					Image = 3278749117,
					Stats = {
						Detections = { [Enum2.StatusEffect.HiddenDetection] = true },
						Range = 16,
						Damage = 8,
						Cooldown = 0.75
					},
					Title = "Precise Aiming",
					Cost = 650
				},
				{
					Image = 3278741672,
					Stats = { Cooldown = 0.5, Range = 17, Damage = 10 },
					Title = "Stronger Equipment",
					Cost = 1800
				},
				{
					Image = 3279537687,
					Stats = { Range = 17, Cooldown = 0.3, Damage = 13 },
					Title = "Akimbo Handguns",
					Cost = 3250
				}
			},
			Defaults = {
				Detections = {
					[Enum2.StatusEffect.FlyingDetection] = false,
					[Enum2.StatusEffect.HiddenDetection] = false
				},
				Price = 300,
				Range = 14,
				Cooldown = 0.9,
				Damage = 3
			}
		},
		Golden = {
			Defaults = {
				Detections = {
					[Enum2.StatusEffect.FlyingDetection] = false,
					[Enum2.StatusEffect.HiddenDetection] = false
				},
				Price = 300,
				Range = 14,
				Cooldown = 1,
				Damage = 3
			},
			Upgrades = {
				{
					Image = 3032133716,
					Stats = { Range = 14, Damage = 4, Cooldown = 1 },
					Title = "Higher Caliber",
					Cost = 100
				},
				{
					Image = 115730014,
					Stats = {
						Detections = { [Enum2.StatusEffect.HiddenDetection] = true },
						Range = 16,
						Cooldown = 0.75,
						Damage = 6
					},
					Title = "Precise Aiming",
					Cost = 500
				},
				{
					Image = 3279537687,
					Stats = { Range = 18, Cooldown = 0.3, Damage = 15 },
					Title = "Double Tap",
					Cost = 4500
				},
				{
					Image = 3278741672,
					Stats = {
						Cooldown = 0.6,
						Damage = 12,
						Range = 18,
						Detections = { [Enum2.StatusEffect.LeadDetection] = true }
					},
					Title = "Golden Deagle",
					Cost = 1500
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
			Shark = { Icon = 89854318503673, Rarity = Enum2.SkinRarity.Uncommon }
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
		BoundingSize = Vector3.new(0, 0, 0)
	}
}