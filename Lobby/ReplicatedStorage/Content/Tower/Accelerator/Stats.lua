local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TowerDPS = require(ReplicatedStorage.Shared.Modules.TowerDPS)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Stats = {
		Default = {
			Defaults = {
				Attributes = { ChargeTime = 5, LaserCooldown = 2.5, LaserTime = 6 },
				Cooldown = 0.25,
				Damage = 12,
				Detections = {
					[Enum2.StatusEffect.FlyingDetection] = false,
					[Enum2.StatusEffect.HiddenDetection] = false,
					[Enum2.StatusEffect.LeadDetection] = true
				},
				Limit = 5,
				MaxAmmo = 9000,
				Price = 7500,
				Range = 19
			},
			Upgrades = {
				{
					Cost = 2000,
					Image = 11821094308,
					Stats = {
						Attributes = { LaserTime = 4 },
						Detections = { [Enum2.StatusEffect.HiddenDetection] = true },
						Extras = { "Overcharge: 9000 -> 11250" },
						Damage = 15,
						MaxAmmo = 11250
					},
					Title = "Extra Juice"
				},
				{
					Cost = 6000,
					Image = 11821094198,
					Stats = {
						Attributes = { LaserTime = 8, ChargeTime = 4 },
						Damage = 25,
						Extras = { "Overcharge: 11250 -> 18750", "Charge Time: 5s -> 4s" },
						MaxAmmo = 18750,
						Range = 21
					},
					Title = "Second Energy Canister"
				},
				{
					Cost = 9500,
					Image = 11821093989,
					Stats = {
						Attributes = { LaserCooldown = 1, LaserTime = 3, ChargeTime = 4 },
						Damage = 40,
						Extras = { "Overcharge: 18750 -> 30000", "Laser Cooldown: 2.5s -> 1s" },
						MaxAmmo = 30000,
						Range = 21
					},
					Title = "Powerhouse Armor"
				},
				{
					Cost = 24500,
					Image = 11821093828,
					Stats = {
						Cooldown = 0.175,
						Damage = 50,
						Extras = { "Overcharge: 30000 -> 50000", "Charge Time: 4s -> 2.5s", "" },
						Attributes = { ChargeTime = 2.5, LaserCooldown = 1, LaserTime = 4.8 },
						MaxAmmo = 50000,
						Range = 22.5
					},
					Title = "Supercharger"
				},
				{
					Cost = 43500,
					Image = 11821093672,
					Stats = {
						Attributes = { ChargeTime = 1.5, LaserTime = 2 },
						Cooldown = 0.125,
						Damage = 60,
						Extras = { "Overcharge: 50000 -> 100000", "Charge Time: 2.5s -> 1.5s", "" },
						MaxAmmo = 100000,
						Range = 24
					},
					Title = "Vessel Of Infinite Destruction"
				}
			}
		}
	},
	Properties = {
		DPS_Display = { DPS = TowerDPS.Accelerator },
		Description = "Charge up a void-gem powered laser to deal exceptional damage at an unmatched rate!",
		Role = Enum2.TowerRole.Offense,
		Price = {
			Type = Enum2.CurrencyType.Gems,
			Value = 2500,
			PreviewText = "REACH LEVEL 50 TO UNLOCK TOWER!",
			Eligible = function(instance)
				local level = instance:WaitForChild("Level", 1)
				return level and level.Value >= 50
			end
		},
		Class = Enum2.TowerType.Ground,
		SkinData = {
			Mage = { Icon = 4088821168, Rarity = Enum2.SkinRarity.Rare },
			Eclipse = { Icon = 4088821168, Rarity = Enum2.SkinRarity.Event },
			Cupid = { Icon = 4088821168, Rarity = Enum2.SkinRarity.Legendary },
			["Ice Witch"] = { Icon = 4088821168, Rarity = Enum2.SkinRarity.Legendary },
			Nuclear = { Icon = 4088821168, Rarity = Enum2.SkinRarity.Rare },
			Navy = { Icon = 4088821168, Rarity = Enum2.SkinRarity.Rare },
			Red = { Icon = 4088821168, Rarity = Enum2.SkinRarity.Rare },
			Ducky = { Icon = 4088821168, Rarity = Enum2.SkinRarity.Legendary },
			Vigilante = { Icon = 4088821168, Rarity = Enum2.SkinRarity.Legendary },
			Plushie = { Icon = 4088821168, Rarity = Enum2.SkinRarity.Exclusive },
			["Ghost Buster"] = { Icon = 4088821168, Rarity = Enum2.SkinRarity.Exclusive },
			Legend = { Icon = 4088821168, Rarity = Enum2.SkinRarity.Event },
			Elite = { Icon = 4343065951, Rarity = Enum2.SkinRarity.Legendary },
			["Speaker Titan"] = { Icon = 4088821168, Rarity = Enum2.SkinRarity.Legendary },
			Senator = { Icon = 4088821168, Rarity = Enum2.SkinRarity.Legendary },
			Dank = { Icon = 18549604688, Rarity = Enum2.SkinRarity.Legendary },
			Fallen = { Icon = 18848269402, Rarity = Enum2.SkinRarity.Legendary },
			["Patient Zero"] = { Icon = 88972169285855, Rarity = Enum2.SkinRarity.Exclusive },
			Disco = { Icon = 96135720673651, Rarity = Enum2.SkinRarity.Legendary },
			Octopus = { Icon = 138359133170089, Rarity = Enum2.SkinRarity.Legendary },
			Champion = { Icon = 129272736506998, Rarity = Enum2.SkinRarity.Ultimate },
			Magician = { Icon = 116772850280844, Rarity = Enum2.SkinRarity.Rare },
			Bunny = { Icon = 99808162793688, Rarity = Enum2.SkinRarity.Common },
			Void = { Icon = 4088821168, Rarity = Enum2.SkinRarity.Legendary },
			Beach = { Icon = 0, Rarity = Enum2.SkinRarity.Uncommon },
			Solar = { DisplayName = "Sun", Icon = 0, Rarity = Enum2.SkinRarity.Uncommon },
			Spooky = { Icon = 83528747884226, Rarity = Enum2.SkinRarity.Uncommon }
		},
		Preview = {
			FieldOfView = 60,
			TowerRotation = CFrame.Angles(0, 3.9269908169872414, 0),
			TowerOffset = Vector3.new(0, 0, 0),
			CameraOffset = CFrame.new(0, 0, 6),
			Icon = 6883268397,
			Thumbnail = 0
		},
		Height = 0,
		Level = 50,
		Category = Enum2.TowerCategory.Hardcore,
		BoundarySize = 1.75,
		BoundingSize = Vector3.new(0, 0, 0)
	}
}