local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TowerDPS = require(ReplicatedStorage.Shared.Modules.TowerDPS)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Stats = {
		Default = {
			Upgrades = {
				{
					Title = "Stickier Slime",
					Image = 120435945409322,
					Cost = 250,
					Stats = {
						Attributes = {
							Slowness = 17.5,
							SlowTime = 3,
							ClipSize = 1,
							ReloadTime = 1.7
						},
						Cooldown = 2.25,
						Range = 13,
						Damage = 10
					},
					Tooltips = {
						{
							ButtonText = "Upgraded <font color=\"rgb(255,185,0)\"><b>Slime</b></font>",
							Content = {
								{ Text = "Slowdown Amount: 15% > 17.5%" }
							}
						}
					}
				},
				{
					Title = "Heavy Globs",
					Image = 121720184434292,
					Cost = 650,
					Stats = {
						Attributes = {
							Slowness = 17.5,
							SlowTime = 3,
							ClipSize = 1,
							ReloadTime = 1.7
						},
						Detections = { [Enum2.StatusEffect.HiddenDetection] = true },
						Cooldown = 2.25,
						Range = 15.5,
						Damage = 20
					}
				},
				{
					Title = "Potent Goo",
					Image = 105885379664792,
					Cost = 2100,
					Stats = {
						Attributes = { Slowness = 20, SlowTime = 5, ClipSize = 1, ReloadTime = 1.2 },
						Cooldown = 2.25,
						Range = 17,
						Damage = 46
					},
					Tooltips = {
						{
							ButtonText = "Upgraded <font color=\"rgb(255,185,0)\"><b>Slime</b></font>",
							Content = {
								{ Text = "Slowdown Amount: 17.5% > 20%" },
								{ Text = "Slowdown Time: 3s > 5s" }
							}
						}
					}
				},
				{
					Title = "Explosive Goo",
					Image = 90312326197262,
					Cost = 4650,
					Stats = {
						Attributes = {
							Slowness = 22.5,
							SlowTime = 5,
							ExplosionRadius = 2.5,
							ClipSize = 1,
							ReloadTime = 0.7
						},
						Detections = { [Enum2.StatusEffect.FlyingDetection] = true },
						Cooldown = 1.8,
						Range = 17,
						Damage = 64
					},
					Tooltips = {
						{
							ButtonText = "Unlocked <font color=\"rgb(255,185,0)\"><b>Explosive Slime</b></font>",
							Content = {
								{ Text = "Slime now explodes on impact, dealing area damage" },
								{ Text = "Explosive Radius: 2.5" }
							}
						},
						{
							ButtonText = "Upgraded <font color=\"rgb(255,185,0)\"><b>Slime</b></font>",
							Content = {
								{ Text = "Slowdown Amount: 20% > 22.5%" }
							}
						},
						{
							ButtonText = "<font color=\"rgb(255,185,0)\"><b>Slime Time</b></font>",
							Content = {
								{ Text = "Slime out the enemies!" }
							}
						}
					}
				}
			},
			Defaults = {
				Attributes = { Slowness = 15, SlowTime = 3, ClipSize = 1, ReloadTime = 2.2 },
				Detections = {
					[Enum2.StatusEffect.FlyingDetection] = false,
					[Enum2.StatusEffect.HiddenDetection] = false,
					[Enum2.StatusEffect.LeadDetection] = false
				},
				Price = 500,
				Range = 11.5,
				Cooldown = 3,
				Damage = 10
			}
		}
	},
	Properties = {
		DPS_Display = { Default = TowerDPS.Default },
		Description = "It's slime time! Fires globs of slime that stick to and slows down enemies!",
		Role = Enum2.TowerRole.Support,
		Class = Enum2.TowerType.Ground,
		Category = Enum2.TowerCategory.Starter,
		Price = { Type = Enum2.CurrencyType.Coins, Value = 300 },
		SkinData = {
			Default = { Icon = 0, Rarity = Enum2.SkinRarity.Common },
			Anemone = { Icon = 0, Rarity = Enum2.SkinRarity.Uncommon }
		},
		Preview = {
			FieldOfView = 60,
			TowerRotation = CFrame.Angles(0, 3.9269908169872414, 0),
			TowerOffset = Vector3.new(0, 0, 0),
			CameraOffset = CFrame.new(0, 0, 6),
			Icon = 0,
			Thumbnail = 0
		},
		BoundarySize = 1.5
	}
}