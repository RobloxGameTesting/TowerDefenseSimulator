local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TowerDPS = require(ReplicatedStorage.Shared.Modules.TowerDPS)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Stats = {
		Default = {
			Defaults = {
				Attributes = { AimTime = 1, ExplosionRadius = 4.5, MustAim = true, Velocity = 30 },
				Cooldown = 1.75,
				Damage = 6,
				Detections = {
					[Enum2.StatusEffect.FlyingDetection] = false,
					[Enum2.StatusEffect.HiddenDetection] = false,
					[Enum2.StatusEffect.LeadDetection] = true
				},
				Price = 575,
				Range = 9
			},
			Upgrades = {
				{
					Cost = 150,
					Image = 0,
					Stats = { Cooldown = 1.5, Range = 11, Damage = 6 },
					Title = "Further Throwing"
				},
				{
					Cost = 500,
					Image = 5523227714,
					Stats = {
						Attributes = { ExplosionRadius = 5.5 },
						Damage = 10
					},
					Title = "Steil Grenade"
				},
				{
					Cost = 1500,
					Image = 5523228733,
					Stats = {
						Attributes = { MustAim = false, Velocity = 20 },
						Cooldown = 1.35,
						Damage = 15,
						Extras = { "Faster Projectile", "No Aim Time" },
						Range = 14
					},
					Title = "Chinalake"
				},
				{
					Cost = 6000,
					Image = 5523229364,
					Stats = {
						Attributes = { ExplosionRadius = 5.5 },
						Cooldown = 1,
						Damage = 34,
						Extras = { "Bigger Explosion" },
						Range = 16
					},
					Title = "Collateral Damage"
				}
			}
		}
	},
	Properties = {
		DPS_Display = { DPS = TowerDPS.Default },
		Description = "Ka-boooom! A great splash damage tower for beginners!",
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
			Ghost = { Icon = 0, Rarity = Enum2.SkinRarity.Uncommon }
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