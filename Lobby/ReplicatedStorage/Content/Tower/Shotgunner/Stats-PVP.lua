local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TowerDPS = require(ReplicatedStorage.Shared.Modules.TowerDPS)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Stats = {
		Default = {
			Upgrades = {
				{
					Image = 5587697635,
					Stats = {
						Cooldown = 1.5,
						Damage = 1,
						Range = 7.5,
						Attributes = { Spread = 45, ShotSize = 8 },
						Detections = {
							[Enum2.StatusEffect.HiddenDetection] = false,
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.LeadDetection] = false
						}
					},
					Title = "Faster Reloading",
					Cost = 150
				},
				{
					Image = 5587697884,
					Stats = {
						Range = 9,
						Detections = {
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = { "10 Pellets", "Tighter Spread" },
						Attributes = { ShotSize = 10, Spread = 40 },
						Cooldown = 1.5,
						Damage = 2
					},
					Title = "Shotgun Knowledge",
					Cost = 1050
				},
				{
					Image = 5587698104,
					Stats = {
						Detections = {
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Attributes = { Spread = 40, ShotSize = 10 },
						Cooldown = 1.25,
						Damage = 4,
						Range = 9.5
					},
					Title = "Slug Madness",
					Cost = 3000
				},
				{
					Image = 5587698246,
					Stats = {
						Range = 11,
						Detections = {
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = { "12 Pellets", "Tighter Spread" },
						Attributes = { ShotSize = 12, Spread = 30 },
						Cooldown = 1,
						Damage = 8
					},
					Title = "Tactical Blowback",
					Cost = 8500
				}
			},
			Defaults = {
				Detections = {
					[Enum2.StatusEffect.FlyingDetection] = false,
					[Enum2.StatusEffect.HiddenDetection] = false,
					[Enum2.StatusEffect.LeadDetection] = false
				},
				Attributes = { ShotSize = 8, Spread = 45 },
				Price = 400,
				Range = 7.5,
				Cooldown = 2,
				Damage = 1
			}
		}
	},
	Properties = {
		DPS_Display = { DPS = TowerDPS.Shotgun },
		Description = "Wields a powerful pump shotgun with small range. Pierces through enemies.",
		Role = Enum2.TowerRole.Offense,
		Price = { Type = Enum2.CurrencyType.Coins, Value = 1000 },
		Class = Enum2.TowerType.Ground,
		SkinData = {
			Classic = { Icon = 4863402918, Rarity = Enum2.SkinRarity.Common },
			Spooky = { Icon = 4863402918, Rarity = Enum2.SkinRarity.Event },
			Ducky = { Icon = 4863402918, Rarity = Enum2.SkinRarity.Uncommon },
			["Hallow Punk"] = { Icon = 4863402918, Rarity = Enum2.SkinRarity.Event },
			Holiday = { Icon = 4863434919, Rarity = Enum2.SkinRarity.Event },
			Vigilante = { Icon = 4088821168, Rarity = Enum2.SkinRarity.Rare },
			Phantom = { Icon = 4088821168, Rarity = Enum2.SkinRarity.Uncommon },
			Slayer = { Icon = 4088821168, Rarity = Enum2.SkinRarity.Legendary },
			["Dance Fever"] = { Icon = 139385538174792, Rarity = Enum2.SkinRarity.Uncommon },
			Gardener = { Icon = 98658379166107, Rarity = Enum2.SkinRarity.Rare },
			Null = { Icon = 0, Rarity = Enum2.SkinRarity.Uncommon }
		},
		Preview = {
			FieldOfView = 60,
			TowerRotation = CFrame.Angles(0, 3.9269908169872414, 0),
			TowerOffset = Vector3.new(0, 0, 0),
			CameraOffset = CFrame.new(0, 0, 6),
			Icon = 9391782332,
			Thumbnail = 0
		},
		Height = 0,
		Category = Enum2.TowerCategory.Intermediate,
		BoundingSize = Vector3.new(0, 0, 0),
		BoundarySize = 1
	}
}