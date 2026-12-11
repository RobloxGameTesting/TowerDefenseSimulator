local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TowerDPS = require(ReplicatedStorage.Shared.Modules.TowerDPS)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Stats = {
		Default = {
			Upgrades = {
				{
					Image = 17847640091,
					Stats = {
						Extras = {},
						Damage = 3,
						Cooldown = 0.22,
						Attributes = { HiddenAssist = false }
					},
					Title = "Greased Guns",
					Cost = 225
				},
				{
					Image = 17847639896,
					Stats = {
						Attributes = { BombDropping = true, HiddenAssist = false },
						Damage = 4
					},
					Title = "Bombs away!",
					Cost = 625,
					Tooltips = {
						{
							ButtonText = "Unlock <font color=\"rgb(255,185,0)\"><b>Bomb Dropping</b></font>",
							Header = "Bomb Dropping",
							Content = {
								{ Text = "Damage: 10" },
								{ Text = "Radius: 3" },
								{ Text = "Cooldown: 4s" }
							}
						},
						{
							ButtonText = "Unlock <font color=\"rgb(46, 206, 255)\"><b>Figure8</b></font>",
							Header = "Flight Path",
							Content = {
								{ Text = "Will fly in a figure 8 pattern." }
							}
						}
					}
				},
				{
					Image = 17847640366,
					Stats = {
						Extras = {},
						Cooldown = 0.15,
						Range = 10,
						Damage = 5,
						Attributes = {
							ExplosionDamage = 30,
							ExplosionRadius = 3,
							SpeedMultiplier = 1.1,
							HiddenAssist = false
						}
					},
					Title = "Aerial Ace",
					Cost = 1500,
					Tooltips = {
						{
							ButtonText = "Upgraded Bombs",
							Header = "Stats",
							Content = {
								{ Text = "Damage: 10 > 30" }
							}
						},
						{
							ButtonText = "Upgraded Plane",
							Header = "Stats",
							Content = {
								{ Text = "Plane Speed: 100 > 110" }
							}
						}
					}
				},
				{
					Image = 17847640366,
					Stats = {
						Detections = { [Enum2.StatusEffect.HiddenDetection] = true },
						Attributes = {
							Buildzone = 10,
							BombTime = 2,
							ExplosionDamage = 30,
							ExplosionRadius = 3,
							HiddenAssist = false
						},
						Damage = 8,
						Range = 10,
						Cooldown = 0.15
					},
					Title = "Spy Plane",
					Cost = 3000,
					Tooltips = {
						{
							ButtonText = "Hidden Assist",
							Header = "Stats",
							Content = {
								{
									Text = "<font color=\"rgb(0, 255, 0)\">Grants hidden detection to nearby towers!</font>"
								},
								{ Text = "Assist Radius: <font color=\"rgb(0, 255, 0)\">10</font>" }
							}
						},
						{
							ButtonText = "Upgraded Bombs",
							Header = "Stats",
							Content = {
								{ Text = "Bomb Time: 4 > 2" }
							}
						}
					}
				},
				{
					Image = 17847640211,
					Stats = {
						Extras = { "Speed increased by 35%" },
						Range = 10,
						Cooldown = 0.12,
						Damage = 14,
						Attributes = {
							Buildzone = 10,
							BombTime = 1.5,
							ExplosionDamage = 45,
							ExplosionRadius = 4,
							SpeedMultiplier = 1.35,
							HiddenAssist = true
						}
					},
					Title = "The Surging Sky",
					Cost = 7000,
					Tooltips = {
						{
							ButtonText = "Upgraded Bombs",
							Header = "Stats",
							Content = {
								{ Text = "Damage: 30 > 45" },
								{ Text = "Radius: 3 > 4" },
								{ Text = "Cooldown: 2 > 1.5s" }
							}
						}
					}
				}
			},
			Defaults = {
				Limit = 8,
				Detections = {
					[Enum2.StatusEffect.FlyingDetection] = true,
					[Enum2.StatusEffect.HiddenDetection] = false,
					[Enum2.StatusEffect.LeadDetection] = false
				},
				Abilities = {
					{
						Name = "Toggle Reverse",
						Description = "Reverses the flight direction of the tower.",
						Price = 0,
						Level = 0,
						Icon = 17846960799,
						Debounce = 8
					}
				},
				Attributes = {
					ExplosionRadius = 3,
					ExplosionDamage = 10,
					BombTime = 4,
					BombDropping = false,
					HiddenAssist = false
				},
				Price = 500,
				Range = 9,
				Cooldown = 0.22,
				Damage = 2
			}
		}
	},
	Properties = {
		DPS_Display = {
			["Gun DPS"] = TowerDPS.Default,
			["Bomb DPS"] = { Calculate = TowerDPS.Bomb, Visible = TowerDPS.HasBombDropping },
			["Total DPS"] = { Calculate = TowerDPS.GunAndBomb, Visible = TowerDPS.HasBombDropping }
		},
		Description = "Flies in a circular path, shooting enemies in its line of fire and dropping bombs.",
		Role = Enum2.TowerRole.Defense,
		Price = { Type = Enum2.CurrencyType.Coins, Value = 1500 },
		Class = Enum2.TowerType.Flying,
		SkinData = {
			Navy = { Icon = 17859247163, Rarity = Enum2.SkinRarity.Rare },
			Purple = { Icon = 17859247791, Rarity = Enum2.SkinRarity.Common },
			Green = { Icon = 17859246778, Rarity = Enum2.SkinRarity.Common },
			Pumpkin = { Icon = 17859247510, Rarity = Enum2.SkinRarity.Event },
			Yellow = { Icon = 17859248807, Rarity = Enum2.SkinRarity.Common },
			["Aerial Ace"] = { Icon = 17859245825, Rarity = Enum2.SkinRarity.Common },
			Red = { Icon = 17859248266, Rarity = Enum2.SkinRarity.Common },
			Easter = { Icon = 137734270861409, Rarity = Enum2.SkinRarity.Legendary },
			["Toy Plane"] = { Icon = 130633804263917, Rarity = Enum2.SkinRarity.Rare },
			Moon = { Icon = 81866909788589, Rarity = Enum2.SkinRarity.Legendary }
		},
		Preview = {
			FieldOfView = 60,
			TowerRotation = CFrame.Angles(0, 3.490658503988659, 0),
			TowerOffset = Vector3.new(0, 0.35, 0),
			CameraOffset = CFrame.new(0, 0, 6),
			Icon = 17859246260,
			Thumbnail = 0
		},
		Height = 0,
		Category = Enum2.TowerCategory.Intermediate,
		BoundingSize = Vector3.new(0, 0, 0)
	}
}