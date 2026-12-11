local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TowerDPS = require(ReplicatedStorage.Shared.Modules.TowerDPS)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Stats = {
		Default = {
			Upgrades = {
				{
					Image = 5525000768,
					Stats = {
						Range = 10,
						Extras = { "Firerate Buff: 10 > 15%" },
						Attributes = { FirerateBuff = 15 }
					},
					Title = "Leadership",
					Cost = 400
				},
				{
					Image = 4594880289,
					Stats = {
						Range = 13,
						Damage = 15,
						Cooldown = 0.6,
						Extras = { "Call to Arms (30s Cooldown)", "Give surrounding towers +10% Firerate for 10s" },
						Attributes = { CTABuff = 10 },
						Detections = {
							[Enum2.StatusEffect.LeadDetection] = true,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.FlyingDetection] = true
						}
					},
					Title = "Call to Arms",
					Cost = 2450
				},
				{
					Image = 5525002879,
					Stats = {
						Extras = { "Firerate Buff: 15% > 17.5%", "Call to Arms (15% Firerate Buff)" },
						Attributes = { FirerateBuff = 17.5, CTABuff = 15 },
						Damage = 30,
						Range = 15
					},
					Title = "Intense Training",
					Cost = 4500
				},
				{
					Image = 17512145719,
					Stats = {
						Extras = {
							"Firerate Buff: 17.5% > 20%",
							"Support Caravan (60 Seconds)",
							"Call to Arms (20% Firerate Buff)"
						},
						Attributes = { FirerateBuff = 20, CTABuff = 20 },
						Damage = 50,
						Range = 17
					},
					Title = "Strength in Numbers",
					Cost = 14000
				}
			},
			Defaults = {
				Abilities = {
					{
						Name = "Call Of Arms",
						DisplayName = "Call to Arms",
						Description = "Gives surrounding towers a temporary cooldown reduction for a short duration.",
						Level = 2,
						Icon = 4594880289,
						Debounce = 30
					},
					{
						Name = "Support Caravan",
						Description = "Summons support APCS that deal damage to enemies within range.",
						Level = 4,
						Icon = 17512145719,
						Debounce = 60,
						Price = 2000,
						ExcludeModes = { "Adidas2026" }
					}
				},
				Detections = {
					[Enum2.StatusEffect.FlyingDetection] = false,
					[Enum2.StatusEffect.HiddenDetection] = false
				},
				Attributes = { FirerateBuff = 10, CTABuff = 30 },
				Price = 650,
				Range = 10,
				Cooldown = 0,
				Damage = 0,
				Limit = 6
			}
		}
	},
	Properties = {
		DPS_Display = { DPS = TowerDPS.Default },
		Description = "The Commander himself. Passively reduces the cooldown of nearby towers, can call to arms for a temporary additional boost, and summons support caravans to aid in battle.",
		Role = Enum2.TowerRole.Support,
		Price = { Type = Enum2.CurrencyType.Coins, Value = 4000 },
		Class = Enum2.TowerType.Ground,
		SkinData = {
			Patriotic = { Icon = 18323544710, Rarity = Enum2.SkinRarity.Legendary },
			Maid = { Icon = 4863537631, Rarity = Enum2.SkinRarity.Legendary },
			General = { Icon = 4592583610, Rarity = Enum2.SkinRarity.Common },
			Bunny = { Icon = 4863537216, Rarity = Enum2.SkinRarity.Event },
			Gargoyle = { Icon = 4592583506, Rarity = Enum2.SkinRarity.Event },
			Eclipse = { Icon = 4088821168, Rarity = Enum2.SkinRarity.Event },
			Bloxy = { Icon = 4863529214, Rarity = Enum2.SkinRarity.Exclusive },
			["Spring Time"] = { Icon = 4863537631, Rarity = Enum2.SkinRarity.Exclusive },
			Ghost = { Icon = 4863529214, Rarity = Enum2.SkinRarity.Event },
			Frost = { Icon = 4863529214, Rarity = Enum2.SkinRarity.Event },
			Victorian = { Icon = 4592584296, Rarity = Enum2.SkinRarity.Common },
			Green = { Icon = 4592583745, Rarity = Enum2.SkinRarity.Common },
			["War Lord"] = { Icon = 4592584419, Rarity = Enum2.SkinRarity.Exclusive },
			Galactic = { Icon = 4592583367, Rarity = Enum2.SkinRarity.Uncommon },
			Neko = { Icon = 4863537631, Rarity = Enum2.SkinRarity.Rare },
			Red = { Icon = 4592583947, Rarity = Enum2.SkinRarity.Common },
			Plushie = { Icon = 4343065951, Rarity = Enum2.SkinRarity.Exclusive },
			Ducky = { Icon = 4343065951, Rarity = Enum2.SkinRarity.Rare },
			Lifeguard = { Icon = 4343065951, Rarity = Enum2.SkinRarity.Event },
			Holiday = { Icon = 4343065951, Rarity = Enum2.SkinRarity.Event },
			Valentines = { Icon = 4343065951, Rarity = Enum2.SkinRarity.Rare },
			Brisk = { Icon = 4343065951, Rarity = Enum2.SkinRarity.Rare },
			Pirate = { Icon = 4088821168, Rarity = Enum2.SkinRarity.Rare },
			Umbra = { Icon = 4088821168, Rarity = Enum2.SkinRarity.Event },
			Phantom = { Icon = 4088821168, Rarity = Enum2.SkinRarity.Legendary },
			Eggrypted = { Icon = 4343065951, Rarity = Enum2.SkinRarity.Rare },
			Vigilante = { Icon = 17507649270, Rarity = Enum2.SkinRarity.Rare },
			Pattern = { Icon = 17507648760, Rarity = Enum2.SkinRarity.Uncommon },
			Fallen = { Icon = 80567934657980, Rarity = Enum2.SkinRarity.Rare },
			Wasteland = { Icon = 93243165798255, Rarity = Enum2.SkinRarity.Legendary },
			Santa = { Icon = 117501182181139, Rarity = Enum2.SkinRarity.Rare },
			Aqua = { Icon = 89379123461384, Rarity = Enum2.SkinRarity.Rare },
			Werewolf = { Icon = 0, Rarity = Enum2.SkinRarity.Legendary },
			Wonderland = { Icon = 137228119208598, Rarity = Enum2.SkinRarity.Legendary },
			["Candy Cane"] = { Icon = 85504021601648, Rarity = Enum2.SkinRarity.Uncommon },
			Director = { Icon = 111213172347168, Rarity = Enum2.SkinRarity.Uncommon },
			Referee = {
				Icon = 89379123461384,
				Rarity = Enum2.SkinRarity.Exclusive,
				AbilityIcons = { ["Call Of Arms"] = 140727292388760 }
			},
			Seal = { Icon = 89379123461384, Rarity = Enum2.SkinRarity.Common }
		},
		Preview = {
			FieldOfView = 60,
			TowerRotation = CFrame.Angles(0, 3.9269908169872414, 0),
			TowerOffset = Vector3.new(0, -0.5, 0),
			CameraOffset = CFrame.new(0, 0, 6),
			Icon = 6883276917,
			Thumbnail = 0
		},
		Height = 0,
		Level = 5,
		Category = Enum2.TowerCategory.Advanced,
		BoundingSize = Vector3.new(0, 0, 0)
	}
}