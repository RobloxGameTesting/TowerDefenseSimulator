local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TowerDPS = require(ReplicatedStorage.Shared.Modules.TowerDPS)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Stats = {
		Default = {
			Defaults = {
				Attributes = {
					BurnDamage = 2,
					BurnTick = 1,
					BurnTime = 3,
					DefenseMelt = 1,
					EnemyBuff = 0,
					TurningSpeed = 4,
					Width = 1.25,
					MaxHits = 3,
					HitboxSpeed = 25
				},
				Cooldown = 0.275,
				Damage = 1,
				Detections = {
					[Enum2.StatusEffect.FlyingDetection] = false,
					[Enum2.StatusEffect.HiddenDetection] = false,
					[Enum2.StatusEffect.LeadDetection] = true
				},
				Price = 900,
				Range = 9
			},
			Upgrades = {
				{
					Cost = 325,
					Image = 3280081327,
					Stats = {
						Attributes = {
							BurnDamage = 2,
							BurnTick = 1,
							BurnTime = 3,
							DefenseMelt = 1,
							EnemyBuff = 0,
							TurningSpeed = 4,
							Width = 1.5,
							MaxHits = 4
						},
						Cooldown = 0.175,
						Damage = 1,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = {},
						Range = 11
					},
					Tooltips = {
						{
							ButtonText = "Upgraded Flames",
							Header = "Stats",
							Content = {
								{ Text = "Max Hits: 3 > 4" },
								{ Text = "Flame Size: 1.25 > 1.5" }
							}
						}
					},
					Title = "Improved Handling"
				},
				{
					Cost = 1000,
					Image = 3304823121,
					Stats = {
						Attributes = {
							BurnDamage = 2,
							BurnTick = 1,
							BurnTime = 3,
							DefenseMelt = 1,
							EnemyBuff = 0,
							TurningSpeed = 4,
							Width = 1.5,
							MaxHits = 5
						},
						Cooldown = 0.175,
						Damage = 2,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = {},
						Range = 11
					},
					Tooltips = {
						{
							ButtonText = "Upgraded Flames",
							Header = "Stats",
							Content = {
								{ Text = "Max Hits: 4 > 5" }
							}
						}
					},
					Title = "Fire Fighting"
				},
				{
					Cost = 2000,
					Image = 3304823988,
					Stats = {
						Attributes = {
							BurnDamage = 5,
							BurnTick = 1,
							BurnTime = 6,
							DefenseMelt = 5,
							EnemyBuff = 0,
							TurningSpeed = 4,
							Width = 1.5,
							MaxHits = 7
						},
						Cooldown = 0.175,
						Damage = 3,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = {},
						Range = 12.5
					},
					Tooltips = {
						{
							ButtonText = "Upgraded Flames",
							Header = "Stats",
							Content = {
								{ Text = "Max Hits: 5 > 7" },
								{ Text = "Burn Damage: 2 > 5" },
								{ Text = "Burn Time: 3s > 6s" },
								{ Text = "Defense Melt: 1 > 5" }
							}
						}
					},
					Title = "Fire Hazard"
				},
				{
					Cost = 3777,
					Image = 3304824958,
					Stats = {
						Attributes = {
							BurnDamage = 10,
							BurnTick = 1,
							BurnTime = 10,
							DefenseMelt = 10,
							EnemyBuff = 0,
							TurningSpeed = 4,
							Width = 1.75,
							MaxHits = 7
						},
						Cooldown = 0.175,
						Damage = 5,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = {},
						Range = 12.5
					},
					Tooltips = {
						{
							ButtonText = "Upgraded Flames",
							Header = "Stats",
							Content = {
								{ Text = "Flame Size: 1.5 > 1.75" },
								{ Text = "Burn Damage: 5 > 10" },
								{ Text = "Burn Time: 6s > 10s" },
								{ Text = "Defense Melt: 5 > 10" }
							}
						}
					},
					Title = "Napalm Thrower"
				},
				{
					Cost = 11111,
					Image = 3304825822,
					Stats = {
						Attributes = {
							BurnDamage = 25,
							BurnTick = 1,
							BurnTime = 10,
							DefenseMelt = 10,
							EnemyBuff = 0,
							TurningSpeed = 4,
							Width = 2.5,
							MaxHits = 10
						},
						Cooldown = 0.175,
						Damage = 9,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = {},
						Range = 14
					},
					Tooltips = {
						{
							ButtonText = "Upgraded Flames",
							Header = "Stats",
							Content = {
								{ Text = "Flame Size: 1.75 > 2.5" },
								{ Text = "Max Hits: 7 > 10" },
								{ Text = "Burn Damage: 10 > 25" }
							}
						}
					},
					Title = "Pyromaniac"
				}
			}
		},
		Golden = {
			Defaults = {
				Attributes = {
					BurnDamage = 2,
					BurnTick = 1,
					BurnTime = 4,
					DefenseMelt = 2,
					EnemyBuff = 0,
					TurningSpeed = 4,
					Width = 1.25,
					MaxHits = 4,
					HitboxSpeed = 25
				},
				Cooldown = 0.275,
				Damage = 1,
				Detections = {
					[Enum2.StatusEffect.FlyingDetection] = false,
					[Enum2.StatusEffect.HiddenDetection] = true,
					[Enum2.StatusEffect.LeadDetection] = true
				},
				Price = 850,
				Range = 9
			},
			Upgrades = {
				{
					Cost = 325,
					Image = 3280081327,
					Stats = {
						Attributes = {
							BurnDamage = 2,
							BurnTick = 1,
							BurnTime = 4,
							DefenseMelt = 2,
							EnemyBuff = 0,
							TurningSpeed = 4,
							Width = 1.5,
							MaxHits = 4
						},
						Cooldown = 0.175,
						Damage = 1,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = {},
						Range = 11
					},
					Tooltips = {
						{
							ButtonText = "Upgraded Flames",
							Header = "Stats",
							Content = {
								{ Text = "Flame Size: 1.25 > 1.5" }
							}
						}
					},
					Title = "Better Handling"
				},
				{
					Cost = 900,
					Image = 3304823121,
					Stats = {
						Attributes = {
							BurnDamage = 2,
							BurnTick = 1,
							BurnTime = 4,
							DefenseMelt = 2,
							EnemyBuff = 0,
							TurningSpeed = 4,
							Width = 1.5,
							MaxHits = 6
						},
						Cooldown = 0.175,
						Damage = 2,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = {},
						Range = 11
					},
					Tooltips = {
						{
							ButtonText = "Upgraded Flames",
							Header = "Stats",
							Content = {
								{ Text = "Max Hits: 4 > 6" }
							}
						}
					},
					Title = "Golden Flare"
				},
				{
					Cost = 2777,
					Image = 3304823988,
					Stats = {
						Attributes = {
							BurnDamage = 5,
							BurnTick = 1,
							BurnTime = 7,
							DefenseMelt = 7,
							EnemyBuff = 0,
							TurningSpeed = 4,
							Width = 1.5,
							MaxHits = 8
						},
						Cooldown = 0.175,
						Damage = 4,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = {},
						Range = 13.5
					},
					Tooltips = {
						{
							ButtonText = "Upgraded Flames",
							Header = "Stats",
							Content = {
								{ Text = "Max Hits: 6 > 8" },
								{ Text = "Burn Damage: 2 > 5" },
								{ Text = "Burn Time: 4s > 7s" },
								{ Text = "Defense Melt: 2 > 7" }
							}
						}
					},
					Title = "Ring Of Fire"
				},
				{
					Cost = 7500,
					Image = 3304824958,
					Stats = {
						Attributes = {
							BurnDamage = 12,
							BurnTick = 1,
							BurnTime = 360,
							DefenseMelt = 10,
							EnemyBuff = 0,
							TurningSpeed = 4,
							Width = 1.75,
							MaxHits = 8
						},
						Cooldown = 0.175,
						Damage = 9,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = {},
						Range = 13.5
					},
					Tooltips = {
						{
							ButtonText = "Upgraded Flames",
							Header = "Stats",
							Content = {
								{ Text = "Flame Size: 1.5 > 1.75" },
								{ Text = "Burn Damage: 5 > 12" },
								{ Text = "Burn Time: 7s > 360s" },
								{ Text = "Defense Melt: 7 > 10" }
							}
						}
					},
					Title = "Eternal Ember"
				},
				{
					Cost = 16000,
					Image = 3304825822,
					Stats = {
						Attributes = {
							BurnDamage = 30,
							BurnTick = 1,
							BurnTime = 360,
							DefenseMelt = 15,
							EnemyBuff = 0,
							TurningSpeed = 4,
							Width = 2.5,
							MaxHits = 10
						},
						Cooldown = 0.175,
						Damage = 12,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = {},
						Range = 15
					},
					Tooltips = {
						{
							ButtonText = "Upgraded Flames",
							Header = "Stats",
							Content = {
								{ Text = "Flame Size: 1.75 > 2.5" },
								{ Text = "Max Hits: 8 > 10" },
								{ Text = "Burn Damage: 12 > 30" },
								{ Text = "Defense Melt: 10 > 15" }
							}
						}
					},
					Title = "Kagutsuchi's Blood"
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
			Reindeer = { Icon = 73700785908697, Rarity = Enum2.SkinRarity.Rare },
			["Fire Breather"] = { Icon = 118662716601914, Rarity = Enum2.SkinRarity.Rare },
			["Scuba Ops"] = { Icon = 0, Rarity = Enum2.SkinRarity.Rare },
			Banned = { Icon = 0, Rarity = Enum2.SkinRarity.Exclusive },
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