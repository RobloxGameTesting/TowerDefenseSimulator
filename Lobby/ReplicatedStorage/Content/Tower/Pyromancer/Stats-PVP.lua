local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TowerDPS = require(ReplicatedStorage.Shared.Modules.TowerDPS)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Stats = {
		Default = {
			Defaults = {
				Attributes = {
					BurnDamage = 1,
					BurnTick = 1,
					BurnTime = 3,
					DefenseMelt = 0,
					EnemyBuff = 0,
					TurningSpeed = 4,
					Width = 1.25,
					MaxHits = 3,
					HitboxSpeed = 25
				},
				Cooldown = 0.25,
				Damage = 1,
				Detections = {
					[Enum2.StatusEffect.FlyingDetection] = false,
					[Enum2.StatusEffect.HiddenDetection] = false,
					[Enum2.StatusEffect.LeadDetection] = true
				},
				Price = 850,
				Range = 7
			},
			Upgrades = {
				{
					Cost = 350,
					Image = 3280081327,
					Stats = {
						Attributes = {
							BurnDamage = 1,
							BurnTick = 0.75,
							BurnTime = 3,
							DefenseMelt = 0,
							EnemyBuff = 0,
							TurningSpeed = 4,
							Width = 1.5,
							MaxHits = 3
						},
						Cooldown = 0.25,
						Damage = 1,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = false,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = { "More range", "Bigger flames" },
						Range = 9
					},
					Title = "Improved Handling"
				},
				{
					Cost = 950,
					Image = 3304823121,
					Stats = {
						Attributes = {
							BurnDamage = 2,
							BurnTick = 0.75,
							BurnTime = 3,
							DefenseMelt = 0,
							EnemyBuff = 0,
							TurningSpeed = 4,
							Width = 1.5,
							MaxHits = 5
						},
						Cooldown = 0.25,
						Damage = 2,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = {},
						Range = 9
					},
					Title = "Fire Fighting"
				},
				{
					Cost = 1500,
					Image = 3304823988,
					Stats = {
						Attributes = {
							BurnDamage = 3,
							BurnTick = 0.5,
							BurnTime = 5,
							DefenseMelt = 5,
							EnemyBuff = 0,
							TurningSpeed = 4,
							Width = 1.5,
							MaxHits = 5
						},
						Cooldown = 0.25,
						Damage = 2,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = { "More burn damage", "Longer burn time", "Defense Melting" },
						Range = 10
					},
					Title = "Fire Hazard"
				},
				{
					Cost = 3800,
					Image = 3304824958,
					Stats = {
						Attributes = {
							BurnDamage = 4,
							BurnTick = 0.5,
							BurnTime = 7.5,
							DefenseMelt = 5,
							EnemyBuff = 0,
							TurningSpeed = 4,
							Width = 1.75,
							MaxHits = 5
						},
						Cooldown = 0.25,
						Damage = 3,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = { "More fire damage", "Longer burn time" },
						Range = 10
					},
					Title = "Napalm Thrower"
				},
				{
					Cost = 9000,
					Image = 3304825822,
					Stats = {
						Attributes = {
							BurnDamage = 8,
							BurnTick = 0.5,
							BurnTime = 10,
							DefenseMelt = 10,
							EnemyBuff = 0,
							TurningSpeed = 4,
							Width = 2.5,
							MaxHits = 8
						},
						Cooldown = 0.25,
						Damage = 6,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = {
							"More burn damage",
							"Longer burn time",
							"More defense melting",
							"Bigger flames"
						},
						Range = 12
					},
					Title = "Pyromaniac"
				}
			}
		},
		Golden = {
			Defaults = {
				Attributes = {
					BurnDamage = 1,
					BurnTick = 1,
					BurnTime = 3,
					DefenseMelt = 0,
					EnemyBuff = 0,
					TurningSpeed = 4,
					Width = 1.25,
					MaxHits = 4,
					HitboxSpeed = 25
				},
				Cooldown = 0.25,
				Damage = 1,
				Detections = {
					[Enum2.StatusEffect.FlyingDetection] = false,
					[Enum2.StatusEffect.HiddenDetection] = true,
					[Enum2.StatusEffect.LeadDetection] = true
				},
				Price = 800,
				Range = 7.5
			},
			Upgrades = {
				{
					Cost = 350,
					Image = 3280081327,
					Stats = {
						Attributes = {
							BurnDamage = 1,
							BurnTick = 0.75,
							BurnTime = 3,
							DefenseMelt = 0,
							EnemyBuff = 0,
							TurningSpeed = 4,
							Width = 1.5,
							MaxHits = 4
						},
						Cooldown = 0.25,
						Damage = 1,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = { "More range", "Bigger flames" },
						Range = 10
					},
					Title = "Better Handling"
				},
				{
					Cost = 750,
					Image = 3304823121,
					Stats = {
						Attributes = {
							BurnDamage = 2,
							BurnTick = 0.75,
							BurnTime = 3,
							DefenseMelt = 0,
							EnemyBuff = 0,
							TurningSpeed = 4,
							Width = 1.5,
							MaxHits = 6
						},
						Cooldown = 0.25,
						Damage = 2,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = { "Stronger Flames" },
						Range = 10
					},
					Title = "Golden Flare"
				},
				{
					Cost = 1750,
					Image = 3304823988,
					Stats = {
						Attributes = {
							BurnDamage = 3,
							BurnTick = 0.5,
							BurnTime = 6,
							DefenseMelt = 5,
							EnemyBuff = 0,
							TurningSpeed = 4,
							Width = 1.5,
							MaxHits = 6
						},
						Cooldown = 0.25,
						Damage = 3,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = { "More burn damage", "Longer burn time", "Defense Melting" },
						Range = 10
					},
					Title = "Ring Of Fire"
				},
				{
					Cost = 5750,
					Image = 3304824958,
					Stats = {
						Attributes = {
							BurnDamage = 6,
							BurnTick = 0.5,
							BurnTime = 12,
							DefenseMelt = 10,
							EnemyBuff = 0,
							TurningSpeed = 4,
							Width = 1.75,
							MaxHits = 6
						},
						Cooldown = 0.25,
						Damage = 4,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = {
							"More fire damage",
							"Longer burn time",
							"Better tick speed",
							"More Defense Melting"
						},
						Range = 10
					},
					Title = "Gilded Arsonist"
				},
				{
					Cost = 9500,
					Image = 3304825822,
					Stats = {
						Attributes = {
							BurnDamage = 8,
							BurnTick = 0.5,
							BurnTime = 20,
							DefenseMelt = 10,
							EnemyBuff = 0,
							TurningSpeed = 4,
							Width = 2.5,
							MaxHits = 10
						},
						Cooldown = 0.25,
						Damage = 8,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = { "More burn damage", "Longer burn time", "Bigger flames" },
						Range = 12
					},
					Title = "Kagutsuchi's Fury"
				}
			}
		}
	},
	Properties = {
		DPS_Display = {
			["Normal DPS"] = TowerDPS.Default,
			["Burn DPS"] = TowerDPS.Burn,
			["Total DPS"] = TowerDPS.DamageOverTime
		},
		Description = "Burn multiple enemies at once and chip away defense.",
		Role = Enum2.TowerRole.Offense,
		Price = { Type = Enum2.CurrencyType.Coins, Value = 1250 },
		Class = Enum2.TowerType.Ground,
		SkinData = {
			Blue = { Icon = 4592601308, Rarity = Enum2.SkinRarity.Common },
			Bunny = { Icon = 4863529214, Rarity = Enum2.SkinRarity.Event },
			Scarecrow = { Icon = 4133666666, Rarity = Enum2.SkinRarity.Event },
			Hazmat = { Icon = 3958491828, Rarity = Enum2.SkinRarity.Common },
			Frost = { Icon = 4863434919, Rarity = Enum2.SkinRarity.Event },
			Ghost = { Icon = 4863529214, Rarity = Enum2.SkinRarity.Event },
			Golden = { Icon = 3958495139, Rarity = Enum2.SkinRarity.Golden },
			Valentines = { Icon = 4690287263, Rarity = Enum2.SkinRarity.Event },
			Acidic = { Icon = 4447248470, Rarity = Enum2.SkinRarity.Uncommon },
			Barbecue = { Icon = 4447248470, Rarity = Enum2.SkinRarity.Event },
			Mage = { Icon = 4447248470, Rarity = Enum2.SkinRarity.Legendary },
			Vigilante = { Icon = 4088821168, Rarity = Enum2.SkinRarity.Uncommon },
			Dwarf = { Icon = 4088821168, Rarity = Enum2.SkinRarity.Event },
			Plushie = { Icon = 110949683234465, Rarity = Enum2.SkinRarity.Exclusive },
			["Pool Party"] = { Icon = 104604814725961, Rarity = Enum2.SkinRarity.Rare },
			["Hallow Punk"] = { Icon = 0, Rarity = Enum2.SkinRarity.Rare },
			Demon = { Icon = 109732078154221, Rarity = Enum2.SkinRarity.Common }
		},
		Preview = {
			FieldOfView = 60,
			TowerRotation = CFrame.Angles(0, 3.9269908169872414, 0),
			TowerOffset = Vector3.new(0, 0, 0),
			CameraOffset = CFrame.new(0, 0, 6),
			Icon = 6883301271,
			Thumbnail = 0
		},
		Height = 0,
		Category = Enum2.TowerCategory.Intermediate,
		BoundingSize = Vector3.new(0, 0, 0)
	}
}