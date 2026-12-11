local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TowerDPS = require(ReplicatedStorage.Shared.Modules.TowerDPS)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Stats = {
		Default = {
			Upgrades = {
				{
					Image = 5587697884,
					Stats = {
						Cooldown = 1.1,
						Damage = 3,
						Range = 8,
						Attributes = { ShotSize = 8, Spread = 5 },
						Detections = {
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.LeadDetection] = false
						}
					},
					Title = "Shotgun Knowledge",
					Cost = 750
				},
				{
					Image = 5587697635,
					Stats = {
						Range = 9.5,
						Detections = {
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.FlyingDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = false
						},
						Extras = { "8 > 9 Pellets", "Larger Spread (5 > 10)" },
						Attributes = { ShotSize = 9, Spread = 10 },
						Cooldown = 0.8,
						Damage = 3
					},
					Title = "Clay Pigeon Training",
					Cost = 1500
				},
				{
					Image = 5587698104,
					Stats = {
						Detections = {
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.FlyingDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = false
						},
						Extras = { "Larger Spread (10 > 25)", "" },
						Attributes = { Spread = 25, ShotSize = 9 },
						Cooldown = 0.8,
						Damage = 7,
						Range = 11
					},
					Title = "Heavier Shells",
					Cost = 6500
				},
				{
					Image = 5587698246,
					Stats = {
						Detections = {
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.FlyingDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = false
						},
						Extras = { "9 > 12 Pellets", "Larger Spread (25 > 40)" },
						Attributes = { ShotSize = 12, Spread = 40 },
						Cooldown = 0.8,
						Damage = 14,
						Range = 13.5
					},
					Title = "Tactical Blowback",
					Cost = 18777
				}
			},
			Defaults = {
				Detections = {
					[Enum2.StatusEffect.FlyingDetection] = false,
					[Enum2.StatusEffect.HiddenDetection] = false,
					[Enum2.StatusEffect.LeadDetection] = false
				},
				Attributes = { ShotSize = 8, Spread = 5 },
				Price = 1500,
				Range = 8,
				Cooldown = 1.1,
				Damage = 2,
				Limit = 9
			}
		}
	},
	Properties = {
		DPS_Display = { DPS = TowerDPS.Shotgun },
		Description = "Wields a powerful pump shotgun that pierces through enemies. Best at close range!",
		Role = Enum2.TowerRole.Offense,
		Price = { Type = Enum2.CurrencyType.Coins, Value = 850 },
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
			Null = { Icon = 0, Rarity = Enum2.SkinRarity.Uncommon },
			Trumpeter = { Icon = 77609727206044, Rarity = Enum2.SkinRarity.Uncommon },
			SciBunny = { Icon = 127092465256309, Rarity = Enum2.SkinRarity.Rare },
			Community = { Icon = 130990879836315, Rarity = Enum2.SkinRarity.Rare },
			["Scuba Ops"] = { Icon = 77156430660934, Rarity = Enum2.SkinRarity.Rare }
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
		BoundarySize = 1,
		EvolvedTo = "EvolvedEnforcer",
		BuyAllLevelsProductId = 3707916598,
		Progression = { MaxLevel = 20, BaseExp = 50, GrowthRate = 1.09 }
	}
}