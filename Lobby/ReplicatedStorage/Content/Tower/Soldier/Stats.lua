local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TowerDPS = require(ReplicatedStorage.Shared.Modules.TowerDPS)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Stats = {
		Default = {
			Defaults = {
				Attributes = { Burst = 3, BurstCool = 0.5 },
				Cooldown = 0.175,
				Damage = 1,
				Detections = {
					[Enum2.StatusEffect.FlyingDetection] = false,
					[Enum2.StatusEffect.HiddenDetection] = false,
					[Enum2.StatusEffect.LeadDetection] = false
				},
				Price = 400,
				Range = 17
			},
			Upgrades = {
				{
					Cost = 100,
					Image = 5523192002,
					Stats = {
						Attributes = { Burst = 3, BurstCool = 0.4 },
						Cooldown = 0.15,
						Damage = 1,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = false,
							[Enum2.StatusEffect.LeadDetection] = false
						},
						Extras = {},
						Range = 17
					},
					Title = "Barracks Training"
				},
				{
					Cost = 700,
					Image = 5523193619,
					Stats = {
						Attributes = { Burst = 4, BurstCool = 0.4 },
						Cooldown = 0.15,
						Damage = 2,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = false
						},
						Extras = { "Increased burst (4)" },
						Range = 19
					},
					Title = "Better Aiming"
				},
				{
					Cost = 1850,
					Image = 5523195646,
					Stats = {
						Attributes = { Burst = 8, BurstCool = 0.4 },
						Cooldown = 0.15,
						Damage = 4,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = false
						},
						Extras = { "Increased burst (8)", "Decreased burst cooldown (0.4s)" },
						Range = 19
					},
					Title = "Equipment Upgrades"
				},
				{
					Cost = 6000,
					Image = 5523196519,
					Stats = {
						Attributes = { Burst = 12, BurstCool = 0.4 },
						Cooldown = 0.15,
						Damage = 10,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = true,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = false
						},
						Extras = { "Increased burst (12)", "" },
						Range = 22
					},
					Title = "Deadliest Soldier"
				}
			}
		},
		Golden = {
			Defaults = {
				Attributes = { Burst = 4, BurstCool = 0.45 },
				Cooldown = 0.15,
				Damage = 1,
				Detections = {
					[Enum2.StatusEffect.FlyingDetection] = true,
					[Enum2.StatusEffect.HiddenDetection] = false,
					[Enum2.StatusEffect.LeadDetection] = false
				},
				Price = 450,
				Range = 17
			},
			Upgrades = {
				{
					Cost = 150,
					Image = 5523192002,
					Stats = {
						Attributes = { Burst = 4, BurstCool = 0.35 },
						Cooldown = 0.12,
						Damage = 1,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = true,
							[Enum2.StatusEffect.HiddenDetection] = false,
							[Enum2.StatusEffect.LeadDetection] = false
						},
						Extras = { "Decreased burst cooldown" },
						Range = 17
					},
					Title = "Trigger Finger"
				},
				{
					Cost = 800,
					Image = 5523193619,
					Stats = {
						Attributes = { Burst = 5, BurstCool = 0.35 },
						Cooldown = 0.12,
						Damage = 2,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = true,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = false
						},
						Extras = { "Increased burst (5)" },
						Range = 20
					},
					Title = "Field Training"
				},
				{
					Cost = 3400,
					Image = 5523195646,
					Stats = {
						Attributes = { Burst = 8, BurstCool = 0 },
						Cooldown = 0.12,
						Damage = 4,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = true,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = false
						},
						Extras = { "Full Auto!" },
						Range = 20
					},
					Title = "Gilded Gear"
				},
				{
					Cost = 11350,
					Image = 5523196519,
					Stats = {
						Attributes = { Burst = 12, BurstCool = 0 },
						Cooldown = 0.12,
						Damage = 12,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = true,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = false
						},
						Extras = { "" },
						Range = 22
					},
					Title = "Maximum Potential"
				}
			}
		}
	},
	Properties = {
		DPS_Display = { DPS = TowerDPS.Burst },
		Description = "A cheap and effective burst tower. Great for early rounds!",
		Role = Enum2.TowerRole.Offense,
		Price = { Type = Enum2.CurrencyType.Coins, Value = 350 },
		Class = Enum2.TowerType.Ground,
		SkinData = {
			Patriotic = { Icon = 0, Rarity = Enum2.SkinRarity.Rare },
			Golden = { Icon = 4793530742, Rarity = Enum2.SkinRarity.Golden },
			Party = { Icon = 3986416465, Rarity = Enum2.SkinRarity.Exclusive },
			Blue = { Icon = 3986413617, Rarity = Enum2.SkinRarity.Common },
			Doughboy = { Icon = 4793530742, Rarity = Enum2.SkinRarity.Common },
			Toy = { Icon = 4793530742, Rarity = Enum2.SkinRarity.Common },
			["Cold Soldier"] = { Icon = 4079607793, Rarity = Enum2.SkinRarity.Uncommon },
			Red = { Icon = 3986415239, Rarity = Enum2.SkinRarity.Common },
			Valentines = { Icon = 3986415239, Rarity = Enum2.SkinRarity.Common },
			Ducky = { Icon = 3986415239, Rarity = Enum2.SkinRarity.Common },
			["Grand Theft"] = { Icon = 3986415239, Rarity = Enum2.SkinRarity.Common },
			Holiday = { Icon = 4343065951, Rarity = Enum2.SkinRarity.Event },
			["Beast Slayer"] = { Icon = 4343065951, Rarity = Enum2.SkinRarity.Event },
			Liberator = { Icon = 4343065951, Rarity = Enum2.SkinRarity.Rare },
			Classic = { Icon = 4343065951, Rarity = Enum2.SkinRarity.Exclusive },
			Toilet = { Icon = 4343065951, Rarity = Enum2.SkinRarity.Legendary },
			["Stealth Ops"] = { Icon = 100325781772079, Rarity = Enum2.SkinRarity.Rare },
			Aerobics = { Icon = 104435661189010, Rarity = Enum2.SkinRarity.Common },
			["Dark Frost"] = { Icon = 79808121861280, Rarity = Enum2.SkinRarity.Uncommon },
			Korblox = { Icon = 70787227887803, Rarity = Enum2.SkinRarity.Event },
			Bunny = { Icon = 90125360452717, Rarity = Enum2.SkinRarity.Uncommon },
			Null = { Icon = 0, Rarity = Enum2.SkinRarity.Uncommon },
			Beach = { Icon = 0, Rarity = Enum2.SkinRarity.Rare },
			Eclipse = { Icon = 107626698099493, Rarity = Enum2.SkinRarity.Uncommon }
		},
		Preview = {
			FieldOfView = 60,
			TowerRotation = CFrame.Angles(0, 3.9269908169872414, 0),
			TowerOffset = Vector3.new(0, 0, 0),
			CameraOffset = CFrame.new(0, 0, 6),
			Icon = 9391770610,
			Thumbnail = 0
		},
		Height = 0,
		Category = Enum2.TowerCategory.Starter,
		BoundingSize = Vector3.new(0, 0, 0)
	}
}