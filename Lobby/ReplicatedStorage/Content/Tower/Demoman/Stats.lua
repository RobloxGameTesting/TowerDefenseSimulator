local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TowerDPS = require(ReplicatedStorage.Shared.Modules.TowerDPS)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Stats = {
		Default = {
			Defaults = {
				Attributes = { AimTime = 1, ExplosionRadius = 4.5, MustAim = true, Velocity = 30 },
				Cooldown = 2.6,
				Damage = 8,
				Detections = {
					[Enum2.StatusEffect.FlyingDetection] = false,
					[Enum2.StatusEffect.HiddenDetection] = false,
					[Enum2.StatusEffect.LeadDetection] = true
				},
				Price = 700,
				Range = 10
			},
			Upgrades = {
				{
					Cost = 300,
					Image = 5523227714,
					Stats = {
						Attributes = { ExplosionRadius = 4.5 },
						Cooldown = 1.9,
						Range = 12,
						Damage = 8
					},
					Title = "Faster Throwing"
				},
				{
					Cost = 950,
					Image = 5523227714,
					Stats = {
						Attributes = { ExplosionRadius = 5 },
						Damage = 18,
						Detections = { [Enum2.StatusEffect.HiddenDetection] = true },
						Extras = { "Explosion Radius: 4.5 -> 5" }
					},
					Title = "Ullapool Caber"
				},
				{
					Cost = 2400,
					Image = 5523228733,
					Stats = {
						Attributes = { MustAim = false, Velocity = 20, ExplosionRadius = 5.5 },
						Cooldown = 1.5,
						Damage = 25,
						Extras = { "Explosion Radius: 5 -> 5.5", "Faster Projectile", "No Aim Time" },
						Range = 14
					},
					Title = "Loch-n-Load"
				},
				{
					Cost = 5500,
					Image = 5523229364,
					Stats = {
						Attributes = { ExplosionRadius = 5.5 },
						Cooldown = 1,
						Damage = 35,
						Extras = { "", "", "" },
						Range = 16
					},
					Title = "Expert's Ordnance"
				}
			}
		},
		Golden = {
			Defaults = {
				Attributes = { AimTime = 0.8, ExplosionRadius = 4.5, MustAim = true, Velocity = 25 },
				Cooldown = 1.95,
				Damage = 10,
				Detections = {
					[Enum2.StatusEffect.FlyingDetection] = false,
					[Enum2.StatusEffect.HiddenDetection] = false,
					[Enum2.StatusEffect.LeadDetection] = true
				},
				Price = 875,
				Range = 12
			},
			Upgrades = {
				{
					Cost = 200,
					Image = 5523227714,
					Stats = {
						Attributes = { ExplosionRadius = 4.5 },
						Cooldown = 1.8,
						Range = 13.5,
						Damage = 10
					},
					Title = "Faster Pitch"
				},
				{
					Cost = 1150,
					Image = 5523227714,
					Stats = {
						Attributes = { ExplosionRadius = 5 },
						Damage = 18,
						Detections = { [Enum2.StatusEffect.HiddenDetection] = true },
						Extras = { "Explosion Radius: 4.5 -> 5" }
					},
					Title = "Golden Handshake"
				},
				{
					Cost = 2650,
					Image = 5523228733,
					Stats = {
						Attributes = { MustAim = false, Velocity = 20, ExplosionRadius = 5.5 },
						Cooldown = 1.1,
						Damage = 25,
						Extras = { "Faster Projectile", "No Aim Time", "Explosion Radius: 5 -> 5.5" },
						Range = 15
					},
					Title = "Loose Cannon"
				},
				{
					Cost = 7750,
					Image = 5523229364,
					Stats = {
						Attributes = { ExplosionRadius = 5.5 },
						Cooldown = 0.45,
						Damage = 25,
						Detections = { [Enum2.StatusEffect.StunImmune] = true },
						Extras = { "", "", "" },
						Range = 17
					},
					Title = "A Thousand Exploding Suns"
				}
			}
		}
	},
	Properties = {
		DPS_Display = { DPS = TowerDPS.Default },
		Description = "Ka-boooom! A great early game splash tower!",
		Role = Enum2.TowerRole.Offense,
		Price = { Type = Enum2.CurrencyType.Coins, Value = 200 },
		Class = Enum2.TowerType.Ground,
		SkinData = {
			Military = { Icon = 3959453189, Rarity = Enum2.SkinRarity.Uncommon },
			Blue = { Icon = 3959453189, Rarity = Enum2.SkinRarity.Common },
			Green = { Icon = 3959449848, Rarity = Enum2.SkinRarity.Common },
			Red = { Icon = 3959449848, Rarity = Enum2.SkinRarity.Common },
			Yellow = { Icon = 3959449848, Rarity = Enum2.SkinRarity.Common },
			Pirate = { Icon = 3959449848, Rarity = Enum2.SkinRarity.Common },
			Fortress = { Icon = 3959449848, Rarity = Enum2.SkinRarity.Uncommon },
			Pumpkin = { Icon = 3959449848, Rarity = Enum2.SkinRarity.Exclusive },
			Ducky = { Icon = 112748767260662, Rarity = Enum2.SkinRarity.Uncommon },
			Ghost = { Icon = 0, Rarity = Enum2.SkinRarity.Uncommon },
			Egg = { Icon = 127330371379323, Rarity = Enum2.SkinRarity.Uncommon },
			Crew = { Icon = 113919822910484, Rarity = Enum2.SkinRarity.Exclusive },
			Golden = { Icon = 100800618077150, Rarity = Enum2.SkinRarity.Golden },
			Beach = { Icon = 0, Rarity = Enum2.SkinRarity.Uncommon },
			Celestial = { Icon = 140064864927584, Rarity = Enum2.SkinRarity.Rare }
		},
		Preview = {
			FieldOfView = 60,
			TowerRotation = CFrame.Angles(0, 3.9269908169872414, 0),
			TowerOffset = Vector3.new(0, 0, 0),
			CameraOffset = CFrame.new(0, 0, 6),
			Icon = 6883281690,
			Thumbnail = 0
		},
		Height = 0,
		Category = Enum2.TowerCategory.Starter,
		BoundingSize = Vector3.new(0, 0, 0)
	}
}