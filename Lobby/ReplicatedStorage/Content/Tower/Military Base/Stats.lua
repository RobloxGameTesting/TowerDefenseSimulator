local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TowerDPS = require(ReplicatedStorage.Shared.Modules.TowerDPS)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Stats = {
		Default = {
			Upgrades = {
				{
					Image = 3877874591,
					Stats = {
						Cooldown = 0,
						Extras = {},
						Attributes = { UnitToSend = "Humvee", SpawnTime = 20 }
					},
					Tooltips = {
						{
							ButtonText = "Upgraded <font color=\"rgb(255,185,0)\"><b>Armory</b></font>",
							Header = "Humvee",
							Content = {
								{ Text = "Unit Spawn Time: 30s -> 20s" }
							}
						}
					},
					Title = "Mechanics",
					Cost = 750
				},
				{
					Image = 3877875003,
					Stats = {
						Extras = {},
						Attributes = { UnitToSend = "Humvee 2" }
					},
					Tooltips = {
						{
							ButtonText = "Upgraded <font color=\"rgb(255,185,0)\"><b>Armory</b></font>",
							Header = "Barbed Wire Humvee",
							Content = {
								{ Text = "Unit Health: 175 -> 275" }
							}
						}
					},
					Title = "Barbed Wire",
					Cost = 1100
				},
				{
					Image = 3877873543,
					Stats = {
						Extras = {},
						Damage = 0,
						Attributes = { UnitToSend = "Humvee 3" }
					},
					Tooltips = {
						{
							ButtonText = "Upgraded <font color=\"rgb(255,185,0)\"><b>Armory</b></font>",
							Header = "Gunner Humvee",
							Content = {
								{ Text = "Unit Health: 275 -> 300" },
								{ Text = "Vehicle Speed: 8 -> 6" },
								{ Text = "Unlocks Mounted Gunner" },
								{ Text = "Gunner Damage: 6" },
								{ Text = "Gunner Cooldown: 0.2s" },
								{ Text = "Gunner Range: 30" },
								{ Text = "Detections: Hidden Detection" }
							}
						}
					},
					Title = "Mounted Gunner",
					Cost = 3500
				},
				{
					Image = 3444568329,
					Stats = {
						Extras = {},
						Damage = 0,
						Attributes = {
							AirstrikeDamage = 125,
							Bombs = 6,
							AirstrikeExplosionRange = 7,
							AirstrikeRange = 4,
							UnitToSend = "Tank",
							SpawnTime = 45
						}
					},
					Tooltips = {
						{
							ButtonText = "Unlocked <font color=\"rgb(255,185,0)\"><b>Airstrike Ability</b></font>",
							Header = "Call in a powerful airstrike on the path!",
							Content = {
								{ Text = "Ability Cost: 500" },
								{ Text = "Ability Cooldown: 60s" },
								{ Text = "Missile Damage: 150" },
								{ Text = "Missile Amount: 6" },
								{ Text = "Explosion Radius: 7" }
							}
						},
						{
							ButtonText = "Upgraded <font color=\"rgb(255,185,0)\"><b>Armory</b></font>",
							Header = "Tank",
							Content = {
								{ Text = "Unit Health: 300 -> 1250" },
								{ Text = "Unit Range: 30 -> 35" },
								{ Text = "Vehicle Speed: 6 -> 3" },
								{ Text = "Gunner Damage: 6 -> 15" },
								{ Text = "Unlocks Explosive Cannon" },
								{ Text = "Explosive Damage: 85" },
								{ Text = "Explosive Radius: 4" },
								{ Text = "Explosive Cooldown: 2s" }
							}
						}
					},
					Title = "Tank",
					Cost = 15000
				},
				{
					Image = 3444568580,
					Stats = {
						Extras = {},
						Damage = 0,
						Attributes = {
							AirstrikeDamage = 200,
							Bombs = 6,
							AirstrikeExplosionRange = 7.5,
							AirstrikeRange = 7,
							UnitToSend = "Railgun Tank"
						}
					},
					Tooltips = {
						{
							ButtonText = "Upgraded <font color=\"rgb(255,185,0)\"><b>Airstrike Ability</b></font>",
							Header = "Call in a powerful airstrike on the path!",
							Content = {
								{ Text = "Missile Damage: 125 -> 200" }
							}
						},
						{
							ButtonText = "Upgraded <font color=\"rgb(255,185,0)\"><b>Armory</b></font>",
							Header = "Railgun Tank",
							Content = {
								{ Text = "Unit Health: 1250 -> 3250" },
								{ Text = "Gunner Damage: 15 -> 25" },
								{ Text = "Explosive Damage: 85 -> 450" },
								{ Text = "Explosive Radius: 4 -> 4.5" },
								{ Text = "Explosive Cooldown: 2s -> 3.75s" }
							}
						}
					},
					Title = "Railgun Tank",
					Cost = 37500
				}
			},
			Defaults = {
				Abilities = {
					{
						Name = "Airstrike",
						Description = "Calls in a powerful airstrike onto the path, dealing large area damage.",
						Price = 500,
						Level = 4,
						Icon = 16899461518,
						Debounce = 60
					}
				},
				Detections = {
					[Enum2.StatusEffect.FlyingDetection] = false,
					[Enum2.StatusEffect.HiddenDetection] = false
				},
				Attributes = { UnitToSend = "Humvee", SpawnTime = 30 },
				Limit = 5,
				Price = 1400,
				Range = 0,
				Cooldown = 0,
				Damage = 0
			}
		}
	},
	Properties = {
		DPS_Display = {
			["Gun DPS"] = {
				Calculate = TowerDPS.ActiveUnitGun,
				Visible = TowerDPS.HasActiveUnitGun
			},
			["Explosion DPS"] = {
				Calculate = TowerDPS.ActiveUnitMissile,
				Visible = TowerDPS.HasActiveUnitMissile
			},
			["Total DPS"] = {
				Calculate = TowerDPS.ActiveUnitTotal,
				Visible = TowerDPS.HasActiveUnitTotal
			}
		},
		Description = "Sends out humvees, tanks, and airstrikes periodically to ravage the battlefield!",
		Role = Enum2.TowerRole.Defense,
		Price = { Type = Enum2.CurrencyType.Coins, Value = 4000 },
		Class = Enum2.TowerType.Ground,
		SkinData = {
			Classic = { Icon = 3877874187, Rarity = Enum2.SkinRarity.Rare },
			Wasteland = { Icon = 78972347785643, Rarity = Enum2.SkinRarity.Rare },
			Cyber = { Icon = 109839701132351, Rarity = Enum2.SkinRarity.Rare },
			["Base 1776"] = { Icon = 82822915671522, Rarity = Enum2.SkinRarity.Rare },
			["Ice Cream"] = { Icon = 0, Rarity = Enum2.SkinRarity.Common },
			Pirate = { Icon = 0, Rarity = Enum2.SkinRarity.Rare }
		},
		Preview = {
			FieldOfView = 60,
			TowerRotation = CFrame.Angles(0, 3.9269908169872414, 0),
			TowerOffset = Vector3.new(0, 1, 0),
			CameraOffset = CFrame.new(0, 0, 6),
			Icon = 6883295548,
			Thumbnail = 0
		},
		BoundarySize = 2.25,
		Height = 0,
		Category = Enum2.TowerCategory.Intermediate,
		BoundingSize = Vector3.new(0, 0, 0),
		EvolvedTo = "EvolvedMechaBase",
		Progression = { MaxLevel = 20, BaseExp = 50, GrowthRate = 1.09 },
		BuyAllLevelsProductId = 3735320022
	}
}