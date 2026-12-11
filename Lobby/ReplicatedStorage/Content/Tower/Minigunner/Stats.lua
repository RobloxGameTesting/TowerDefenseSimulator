local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TowerDPS = require(ReplicatedStorage.Shared.Modules.TowerDPS)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Stats = {
		Default = {
			Defaults = {
				Detections = {
					[Enum2.StatusEffect.FlyingDetection] = false,
					[Enum2.StatusEffect.HiddenDetection] = false
				},
				Attributes = { RevTime = 1.4, SlowTime = 1 },
				Price = 1850,
				Range = 16,
				Cooldown = 0.15,
				Damage = 2
			},
			Upgrades = {
				{
					Image = 15184753790,
					Stats = {
						Detections = { [Enum2.StatusEffect.HiddenDetection] = true },
						Range = 16,
						Cooldown = 0.12,
						Damage = 2,
						Attributes = { RevTime = 1.2 },
						Extras = { "Faster Rev Time (1.4 > 1.2)" }
					},
					Title = "Improved Handling",
					Cost = 350
				},
				{
					Image = 15184753514,
					Stats = { Range = 18, Cooldown = 0.12, Hidden = true, Damage = 3 },
					Title = "Specialized Tech",
					Cost = 1500
				},
				{
					Image = 15184753289,
					Stats = {
						Damage = 7,
						Cooldown = 0.1,
						Range = 18,
						Attributes = { RevTime = 1 },
						Extras = { "Faster Rev Time (1.2 >1)" }
					},
					Title = "Geared Up",
					Cost = 6500
				},
				{
					Image = 15184752970,
					Stats = {
						Range = 21,
						Damage = 16,
						Cooldown = 0.1,
						Attributes = { RevTime = 1 },
						Extras = { "" }
					},
					Title = "Futuristic Armory",
					Cost = 21500
				}
			}
		},
		Golden = {
			Defaults = {
				Detections = {
					[Enum2.StatusEffect.FlyingDetection] = false,
					[Enum2.StatusEffect.HiddenDetection] = false
				},
				Attributes = { RevTime = 0.8, SlowTime = 1 },
				Price = 2400,
				Range = 16,
				Cooldown = 0.16,
				Damage = 3
			},
			Upgrades = {
				{
					Image = 15184753790,
					Stats = {
						Detections = { [Enum2.StatusEffect.HiddenDetection] = true },
						Range = 16,
						Cooldown = 0.12,
						Damage = 3,
						Attributes = { RevTime = 0.8 }
					},
					Title = "Improved Handling",
					Cost = 1000
				},
				{
					Image = 15184753514,
					Stats = { Range = 20, Damage = 7, Cooldown = 0.12 },
					Title = "Thermal Vision",
					Cost = 4800
				},
				{
					Image = 15184753289,
					Stats = {
						Cooldown = 0.1,
						Range = 20,
						Damage = 13,
						Attributes = { RevTime = 0.6 },
						Extras = { "Faster Rev Time (0.6)" }
					},
					Title = "High Tech Armory",
					Cost = 13500
				},
				{
					Image = 15184752970,
					Stats = {
						Damage = 20,
						Range = 22,
						Cooldown = 0.1,
						Attributes = { RevTime = 0.6 },
						Extras = { "" }
					},
					Title = "24 Karat Gatling Gun",
					Cost = 27500
				}
			}
		}
	},
	Properties = {
		DPS_Display = { Default = TowerDPS.Default },
		Description = "Absolute spray and pray! A fast-firerate tower that carries a heavy minigun and mows down enemies.",
		Role = Enum2.TowerRole.Offense,
		Price = { Type = Enum2.CurrencyType.Coins, Value = 8000 },
		Class = Enum2.TowerType.Ground,
		SkinData = {
			["Golden Plushie"] = { Icon = 18563673298, Rarity = Enum2.SkinRarity.Exclusive },
			Ghost = { Icon = 4863529214, Rarity = Enum2.SkinRarity.Event },
			Twitter = { Icon = 4676013057, Rarity = Enum2.SkinRarity.Exclusive },
			Winter = { Icon = 4343076813, Rarity = Enum2.SkinRarity.Event },
			["Black Ops"] = { Icon = 3958845964, Rarity = Enum2.SkinRarity.Common },
			Pumpkin = { Icon = 4125170145, Rarity = Enum2.SkinRarity.Event },
			Party = { Icon = 3958840529, Rarity = Enum2.SkinRarity.Exclusive },
			Xmas = { Icon = 4538504114, Rarity = Enum2.SkinRarity.Event },
			Blue = { Icon = 3958831177, Rarity = Enum2.SkinRarity.Common },
			Bunny = { Icon = 4863414906, Rarity = Enum2.SkinRarity.Event },
			Heavy = { Icon = 4343076813, Rarity = Enum2.SkinRarity.Common },
			Golden = { Icon = 3958844258, Rarity = Enum2.SkinRarity.Golden },
			Hazmat = { Icon = 4961734585, Rarity = Enum2.SkinRarity.Common },
			Wraith = { Icon = 4497119837, Rarity = Enum2.SkinRarity.Rare },
			Green = { Icon = 3958838799, Rarity = Enum2.SkinRarity.Common },
			Toy = { Icon = 4793469431, Rarity = Enum2.SkinRarity.Uncommon },
			Frost = { Icon = 4863434919, Rarity = Enum2.SkinRarity.Event },
			Crusader = { Icon = 4088821168, Rarity = Enum2.SkinRarity.Event },
			Community = { Icon = 4863434919, Rarity = Enum2.SkinRarity.Exclusive },
			Ducky = { Icon = 4863434919, Rarity = Enum2.SkinRarity.Rare },
			Beach = { Icon = 4863434919, Rarity = Enum2.SkinRarity.Event },
			Plushie = { Icon = 4863434919, Rarity = Enum2.SkinRarity.Exclusive },
			Holiday = { Icon = 4863434919, Rarity = Enum2.SkinRarity.Event },
			["Space Elite"] = { Icon = 4793469431, Rarity = Enum2.SkinRarity.Uncommon },
			Phantom = { Icon = 4793469431, Rarity = Enum2.SkinRarity.Rare },
			Warlord = { Icon = 4793469431, Rarity = Enum2.SkinRarity.Event },
			Trucker = { Icon = 3270010000, Rarity = Enum2.SkinRarity.Legendary },
			Sweaking = { Icon = 4343065951, Rarity = Enum2.SkinRarity.Rare },
			Chad = { Icon = 4343065951, Rarity = Enum2.SkinRarity.Legendary },
			Fallen = { Icon = 18739982182, Rarity = Enum2.SkinRarity.Rare },
			["Road Rage"] = { Icon = 127265987839477, Rarity = Enum2.SkinRarity.Rare },
			Nutcracker = { Icon = 123307115343441, Rarity = Enum2.SkinRarity.Uncommon },
			Gardener = { Icon = 82544636570442, Rarity = Enum2.SkinRarity.Rare },
			Cursed = { Icon = 0, Rarity = Enum2.SkinRarity.Rare },
			Chocolatier = { Icon = 123838075161800, Rarity = Enum2.SkinRarity.Uncommon },
			Ox = { Icon = 74202120404385, Rarity = Enum2.SkinRarity.Uncommon },
			Easter = { Icon = 125949955504104, Rarity = Enum2.SkinRarity.Common }
		},
		Preview = {
			FieldOfView = 60,
			TowerRotation = CFrame.Angles(0, 3.9269908169872414, 0),
			TowerOffset = Vector3.new(0, 0, 0),
			CameraOffset = CFrame.new(0, 0, 6),
			Icon = 6883296891,
			Thumbnail = 0
		},
		Height = 0,
		Level = 15,
		Category = Enum2.TowerCategory.Advanced,
		BoundingSize = Vector3.new(0, 0, 0),
		EvolvedTo = "EvolvedJuggernaut",
		Progression = { MaxLevel = 20, BaseExp = 50, GrowthRate = 1.09 },
		BuyAllLevelsProductId = 3602482786
	}
}