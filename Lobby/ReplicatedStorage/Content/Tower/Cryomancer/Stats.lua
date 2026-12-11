local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TowerDPS = require(ReplicatedStorage.Shared.Modules.TowerDPS)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Stats = {
		Default = {
			Defaults = {
				Attributes = {
					HitboxSpeed = 20,
					MaxHits = 3,
					ReloadTime = 2,
					DebuffLength = 2,
					SlowPercent = 7.5,
					MaxSlow = 15,
					DebuffDamage = 0,
					TickRate = 1,
					DefenseMelt = 5,
					CanFreeze = false,
					FreezeTime = 0.75,
					TurningSpeed = 4,
					Width = 1.25
				},
				Cooldown = 0.2,
				MaxAmmo = 25,
				Damage = 0,
				Detections = {
					[Enum2.StatusEffect.FlyingDetection] = false,
					[Enum2.StatusEffect.HiddenDetection] = false,
					[Enum2.StatusEffect.LeadDetection] = true
				},
				Price = 250,
				Range = 11
			},
			Upgrades = {
				{
					Cost = 200,
					Image = 15686403377,
					Stats = {
						Attributes = { SlowPercent = 10, MaxSlow = 20, DebuffLength = 3 },
						MaxAmmo = 25,
						Range = 13.5,
						Extras = {}
					},
					Tooltips = {
						{
							ButtonText = "Upgraded <font color=\"rgb(255,185,0)\"><b>Cryo Gun</b></font>",
							Content = {
								{ Text = "Chill Slowness: 7.5% -> 10%" },
								{ Text = "❄️ Max Slowness: 15% -> 20%" },
								{ Text = "Debuff Duration: 2 -> 3" }
							}
						}
					},
					Title = "Frosty Gear"
				},
				{
					Cost = 935,
					Image = 15686403176,
					Stats = {
						Attributes = { DebuffDamage = 3, DefenseMelt = 7 },
						Range = 13.5,
						MaxAmmo = 50,
						DebuffLength = 4,
						Extras = {}
					},
					Tooltips = {
						{
							ButtonText = "Upgraded <font color=\"rgb(255,185,0)\"><b>Cryo Gun</b></font>",
							Content = {
								{ Text = "Ammo: 25 -> 50" },
								{ Text = "Defense Melt: 5% -> 7%" },
								{ Text = "Chilled Enemies now take tick-based damage" },
								{ Text = "❄️ Tick Damage: 4" }
							}
						}
					},
					Title = "Freezing Tanks"
				},
				{
					Cost = 2750,
					Image = 15686403037,
					Stats = {
						Attributes = {
							HitboxWidth = 1.75,
							DebuffLength = 5,
							DebuffDamage = 5,
							SlowPercent = 12.5,
							MaxHits = 4,
							MaxSlow = 25
						},
						Damage = 3,
						Extras = {}
					},
					Tooltips = {
						{
							ButtonText = "Upgraded <font color=\"rgb(255,185,0)\"><b>Cryo Gun</b></font>",
							Content = {
								{ Text = "Chill Slowness: 10% -> 12.5%" },
								{ Text = "❄️ Max Slowness: 20% -> 25%" },
								{ Text = "Larger Frost Beam (1.25 -> 1.75)" },
								{ Text = "Debuff Duration: 3 -> 5" },
								{ Text = "❄️ Tick Damage: 3 -> 5" }
							}
						}
					},
					Title = "Ice Commando"
				},
				{
					Cost = 6250,
					Image = 15686402849,
					Stats = {
						Attributes = {
							MaxHits = 6,
							MaxSlow = 25,
							DebuffDamage = 10,
							CanFreeze = true,
							Width = 2.25,
							ReloadTime = 1.25,
							DefenseMelt = 10
						},
						Damage = 6,
						Range = 15,
						MaxAmmo = 70,
						Extras = {}
					},
					Tooltips = {
						{
							ButtonText = "Upgraded <font color=\"rgb(255,185,0)\"><b>Cryo Gun</b></font>",
							Content = {
								{ Text = "Ammo: 50 -> 70" },
								{ Text = "Even Larger Frost Beam (1.75 -> 2.25)" },
								{ Text = "❄️ Tick Damage: 5 -> 10" },
								{ Text = "Max Hits: 4 -> 6" },
								{ Text = "Reload Time: 2 -> 1.25" },
								{ Text = "Defense Melt: 7% -> 10%" }
							}
						}
					},
					Title = "Winter's Fury"
				}
			}
		}
	},
	Properties = {
		DPS_Display = {
			["Normal DPS"] = TowerDPS.Ammo,
			["Chill DPS"] = TowerDPS.Debuff,
			["Total DPS"] = TowerDPS.AmmoDamageOverTime
		},
		Description = "Chill and freeze hordes of enemies in a wave of frost.",
		Role = Enum2.TowerRole.Defense,
		Class = Enum2.TowerType.Ground,
		Preview = {
			FieldOfView = 60,
			TowerRotation = CFrame.Angles(0, 3.6651914291880923, 0),
			TowerOffset = Vector3.new(0, 0.375, 0),
			CameraOffset = CFrame.new(0, 0, 6),
			Icon = 6883301271,
			Thumbnail = 0
		},
		SkinData = {
			["Krampus Slayer"] = { Icon = 4056868908, Rarity = Enum2.SkinRarity.Event }
		},
		Height = 0,
		Category = Enum2.TowerCategory.Exclusive,
		BoundingSize = Vector3.new(0, 0, 0)
	}
}