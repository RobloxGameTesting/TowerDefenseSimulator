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
						Cooldown = 25,
						Extras = {},
						Attributes = { UnitToSend = "Humvee", SpawnTime = 25 }
					},
					Title = "Mechanics",
					Cost = 200
				},
				{
					Image = 3877875003,
					Stats = {
						Extras = { "Health: 60 -> 100" },
						Attributes = { UnitToSend = "Humvee 2" }
					},
					Title = "Barbed Wire",
					Cost = 400
				},
				{
					Image = 3877873543,
					Stats = {
						Extras = { "Mounted gunner", "Gunner Damage: 4" },
						Damage = 3,
						Attributes = { UnitToSend = "Humvee 3" }
					},
					Title = "Mounted Gunner",
					Cost = 1750
				},
				{
					Image = 3444568329,
					Stats = {
						Extras = {
							"Health: 100 -> 500",
							"Gunner Damage: 4 -> 7",
							"Explosion Damage: 36",
							"Airstrike ability",
							"Airstrike damage: 450"
						},
						Damage = 10,
						Attributes = {
							AirstrikeDamage = 75,
							Bombs = 6,
							AirstrikeExplosionRange = 8,
							AirstrikeRange = 4,
							UnitToSend = "Tank"
						}
					},
					Title = "Tank",
					Cost = 7500
				},
				{
					Image = 3444568580,
					Stats = {
						Extras = {
							"Health: 500 -> 1600",
							"Gunner Damage: 7 -> 20",
							"Explosion Damage: 36 -> 64",
							"Airstrike damage: 450 -> 750",
							"Airstrike explosion range: 8 -> 12"
						},
						Damage = 24,
						Attributes = {
							AirstrikeDamage = 125,
							Bombs = 6,
							AirstrikeExplosionRange = 12,
							AirstrikeRange = 6,
							UnitToSend = "Railgun Tank"
						}
					},
					Title = "Railgun Tank",
					Cost = 25000
				}
			},
			Defaults = {
				Abilities = {
					{
						Name = "Airstrike",
						Price = 250,
						Level = 4,
						Icon = 16899461518,
						Debounce = 45
					}
				},
				Detections = {
					[Enum2.StatusEffect.FlyingDetection] = false,
					[Enum2.StatusEffect.HiddenDetection] = false
				},
				Attributes = { UnitToSend = "Humvee", SpawnTime = 40 },
				Limit = 5,
				Price = 400,
				Range = 0,
				Cooldown = 45,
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
		Description = "Send out a vehicle every couple of seconds to run over and shoot enemies.",
		Role = Enum2.TowerRole.Defense,
		Price = { Type = Enum2.CurrencyType.Coins, Value = 4000 },
		Class = Enum2.TowerType.Ground,
		SkinData = {
			Classic = { Icon = 3877874187, Rarity = Enum2.SkinRarity.Rare },
			Wasteland = { Icon = 78972347785643, Rarity = Enum2.SkinRarity.Rare },
			Cyber = { Icon = 109839701132351, Rarity = Enum2.SkinRarity.Rare },
			["Base 1776"] = { Icon = 82822915671522, Rarity = Enum2.SkinRarity.Rare }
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
		BoundingSize = Vector3.new(0, 0, 0)
	}
}