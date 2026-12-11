local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TowerDPS = require(ReplicatedStorage.Shared.Modules.TowerDPS)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Stats = {
		Default = {
			Upgrades = {
				{
					Image = 102914016108099,
					Stats = {
						Attributes = { ReloadSpeed = 6 },
						Range = 10,
						Damage = 1
					},
					Tooltips = {
						{
							ButtonText = "Upgraded <font color=\"rgb(255,185,0)\"><b>Reload</b></font>",
							Content = {
								{ Text = "Burst Cooldown: 1.2s > 0.6s" }
							}
						}
					},
					Title = "Faster Reloading",
					Cost = 200
				},
				{
					Image = 128999577258285,
					Stats = {
						Attributes = {
							Burst = 8,
							PoisonDamage = 3,
							PoisonLength = 6,
							ReloadSpeed = 6,
							Slowness = 20
						},
						Extras = {},
						Range = 14,
						Damage = 1
					},
					Tooltips = {
						{
							ButtonText = "Upgraded <font color=\"rgb(255,185,0)\"><b>Weapon</b></font>",
							Header = "Weapon Upgrade",
							Content = {
								{ Text = "Burst: 4 > 8" },
								{ Text = "Poison Damage: 1 > 3" },
								{ Text = "Slowness on Hit: 20%" }
							}
						}
					},
					Title = "Poisonous Bullets",
					Cost = 800
				},
				{
					Image = 113002281422021,
					Stats = {
						Attributes = {
							Burst = 20,
							PoisonDamage = 3,
							PoisonLength = 6,
							Slowness = 20,
							ReloadSpeed = 6,
							DefenseMelt = 3
						},
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = {},
						Range = 14,
						Cooldown = 0.12,
						Damage = 4
					},
					Tooltips = {
						{
							ButtonText = "Upgraded <font color=\"rgb(255,185,0)\"><b>Weapon</b></font>",
							Header = "Weapon Upgrade",
							Content = {
								{ Text = "Burst: 8 > 20" },
								{ Text = "Defense Melt: 3" }
							}
						}
					},
					Title = "Sinister Gear",
					Cost = 3500
				},
				{
					Image = 119544300071007,
					Stats = {
						Attributes = {
							Burst = 10,
							PoisonLength = 10,
							ReloadSpeed = 0,
							PoisonDamage = 10,
							DefenseMelt = 3,
							Slowness = 30
						},
						Extras = {},
						Range = 18,
						Damage = 8,
						Cooldown = 0.12
					},
					Tooltips = {
						{
							ButtonText = "Upgraded <font color=\"rgb(255,185,0)\"><b>Weapon</b></font>",
							Header = "Weapon Upgrade",
							Content = {
								{ Text = "Full Auto Minigun" },
								{ Text = "Poison Damage: 3 > 10" },
								{ Text = "Poison Length: 6 > 10" },
								{ Text = "Slowness on Hit: 20% > 30%" }
							}
						}
					},
					Title = "Going Nuclear!",
					Cost = 14000
				}
			},
			Defaults = {
				Attributes = {
					Burst = 4,
					ReloadSpeed = 12,
					PoisonLength = 6,
					PoisonDamage = 1,
					PoisonTick = 1,
					DefenseMelt = 0,
					Slowness = 10
				},
				Detections = {
					[Enum2.StatusEffect.FlyingDetection] = false,
					[Enum2.StatusEffect.HiddenDetection] = false,
					[Enum2.StatusEffect.LeadDetection] = true
				},
				Price = 525,
				Range = 10,
				Cooldown = 0.12,
				Damage = 1
			}
		}
	},
	Properties = {
		DPS_Display = {
			["Gun DPS"] = TowerDPS.Burst,
			["Poison DPS"] = TowerDPS.Poison,
			["Total DPS"] = TowerDPS.BurstDamageOverTime
		},
		Description = "Shoot a burst of poison bullets that slow down enemies!",
		Role = Enum2.TowerRole.Offense,
		Class = Enum2.TowerType.Ground,
		Preview = {
			FieldOfView = 60,
			TowerRotation = CFrame.Angles(0, 3.9269908169872414, 0),
			TowerOffset = Vector3.new(0, 0, 0),
			CameraOffset = CFrame.new(0, 0, 6),
			Icon = 90181586755701,
			Thumbnail = 0
		},
		SkinData = {
			Phantom = { Icon = 6883307471, Rarity = Enum2.SkinRarity.Legendary }
		},
		Height = 0,
		Category = Enum2.TowerCategory.Exclusive,
		BoundingSize = Vector3.new(0, 0, 0)
	}
}