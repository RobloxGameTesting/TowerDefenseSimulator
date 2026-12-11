local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TowerDPS = require(ReplicatedStorage.Shared.Modules.TowerDPS)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Stats = {
		Default = {
			Defaults = {
				Detections = {
					[Enum2.StatusEffect.FlyingDetection] = false,
					[Enum2.StatusEffect.HiddenDetection] = false,
					[Enum2.StatusEffect.LeadDetection] = true
				},
				Attributes = {
					MaxHits = 2,
					ProjectileSpeed = 60,
					DebuffLength = 0.2,
					FreezeTime = 0.2,
					SlowPercent = 15,
					MaxSlow = 15,
					DebuffDamage = 0,
					TickRate = 0.25,
					DefenseMelt = 0,
					CanFreeze = true
				},
				Price = 850,
				Range = 12,
				Cooldown = 0.8,
				Damage = 4,
				Limit = 12
			},
			Upgrades = {
				{
					Image = 15686412605,
					Stats = {
						Cooldown = 0.6,
						Range = 15,
						Detections = { [Enum2.StatusEffect.HiddenDetection] = true },
						Attributes = { DebuffLength = 0.3, FreezeTime = 0.3 },
						Damage = 4
					},
					Tooltips = {
						{
							ButtonText = "Upgraded <font color=\"rgb(255,185,0)\"><b>Freeze</b></font>",
							Content = {
								{ Text = "🧊 Freeze Time: 0.2s -> 0.3s" },
								{ Text = "🧊 Chill Time: 0.2s -> 0.3s" }
							}
						}
					},
					Title = "Endurance",
					Cost = 350
				},
				{
					Image = 15686412501,
					Stats = {
						Damage = 8,
						Range = 15,
						Attributes = {
							MaxHits = 3,
							SlowPercent = 25,
							MaxSlow = 25,
							DefenseMelt = 15
						},
						Extras = {}
					},
					Tooltips = {
						{
							ButtonText = "Upgraded <font color=\"rgb(255,185,0)\"><b>Freeze</b></font>",
							Content = {
								{ Text = "Slowdown Per Hit: 15% -> 25%" },
								{ Text = "Max Hits: 2 -> 3" },
								{ Text = "Now melts defense. 15% per hit" }
							}
						}
					},
					Title = "Piercing Cold",
					Cost = 1500
				},
				{
					Image = 15686412400,
					Stats = { Extras = {}, Damage = 12, Cooldown = 0.45, Range = 17.5 },
					Title = "Subzero Hero",
					Cost = 3800
				},
				{
					Image = 15686412306,
					Stats = {
						Attributes = {
							DebuffLength = 0.6,
							FreezeTime = 0.6,
							ProjectileSpeed = 90,
							MaxHits = 4,
							DefenseMelt = 35
						},
						Extras = {
							"🧊 Freeze Time: 0.3s -> 0.6s",
							"🧊 Chill Time: 0.3s -> 0.6s",
							"Faster projectile speed",
							"Now melts 35% defense per hit"
						},
						Damage = 53,
						Range = 22.5,
						Cooldown = 0.9
					},
					Tooltips = {
						{
							ButtonText = "Upgraded <font color=\"rgb(255,185,0)\"><b>Freeze</b></font>",
							Content = {
								{ Text = "🧊 Freeze Time: 0.3s -> 0.6s" },
								{ Text = "🧊 Chill Time: 0.3s -> 0.6s" },
								{ Text = "Projectile Speed: 60 -> 90" },
								{ Text = "Defense Melt: 15% -> 35%" }
							}
						}
					},
					Title = "Hyper Icer Rifle",
					Cost = 9500
				}
			}
		}
	},
	Properties = {
		DPS_Display = { Default = TowerDPS.Default },
		Description = "Pierce multiple enemies with an ice rifle, freezing them in place!",
		Role = Enum2.TowerRole.Defense,
		Class = Enum2.TowerType.Ground,
		SkinData = {
			Lunar = {
				DisplayName = "Moon",
				Icon = 90711217346331,
				Rarity = Enum2.SkinRarity.Common
			}
		},
		Preview = {
			FieldOfView = 60,
			TowerRotation = CFrame.Angles(0, 2.792526803190927, 0),
			TowerOffset = Vector3.new(0, 0, 0),
			CameraOffset = CFrame.new(0, 0, 6),
			Icon = 6883288730,
			Thumbnail = 0
		},
		Height = 0,
		Category = Enum2.TowerCategory.Exclusive,
		BoundingSize = Vector3.new(0, 0, 0)
	}
}