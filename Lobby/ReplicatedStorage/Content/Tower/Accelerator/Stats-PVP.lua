local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TowerDPS = require(ReplicatedStorage.Shared.Modules.TowerDPS)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Stats = {
		Default = {
			Defaults = {
				Attributes = { ChargeTime = 2.5, LaserCooldown = 2, LaserTime = 6 },
				Cooldown = 0.2,
				Damage = 10,
				Detections = {
					[Enum2.StatusEffect.FlyingDetection] = false,
					[Enum2.StatusEffect.HiddenDetection] = false,
					[Enum2.StatusEffect.LeadDetection] = true
				},
				Limit = 8,
				MaxAmmo = 300,
				Price = 4250,
				Range = 18
			},
			Upgrades = {
				{
					Cost = 750,
					Image = 11821094308,
					Stats = {
						Attributes = { LaserTime = 4 },
						Damage = 13,
						Detections = { [Enum2.StatusEffect.HiddenDetection] = true }
					},
					Range = 20,
					MaxAmmo = 300,
					Title = "Extra Juice"
				},
				{
					Cost = 2000,
					Image = 11821094198,
					Stats = {
						Attributes = { LaserTime = 8 },
						Extras = { "Overcharge: 300 -> 600" },
						MaxAmmo = 600,
						Range = 18,
						Damage = 13
					},
					Title = "Second Energy Canister"
				},
				{
					Cost = 4500,
					Image = 11821093989,
					Stats = {
						Attributes = { LaserTime = 3 },
						Damage = 30,
						Extras = {},
						MaxAmmo = 600,
						Cooldown = 0.15,
						Range = 20
					},
					Title = "Powerhouse Armor"
				},
				{
					Cost = 12000,
					Image = 11821093828,
					Stats = {
						Cooldown = 0.1,
						Damage = 28,
						Extras = { "Overcharge: 600 -> 1280", "Faster Charge" },
						Attributes = { ChargeTime = 1.5, LaserTime = 4.8 },
						MaxAmmo = 1280,
						Range = 20
					},
					Title = "Supercharger"
				},
				{
					Cost = 28500,
					Image = 11821093672,
					Stats = {
						Attributes = { ChargeTime = 1.5, LaserTime = 2 },
						Cooldown = 0.1,
						Damage = 72,
						Extras = { "Overcharge: 1280 -> 2400" },
						MaxAmmo = 2400,
						Range = 23
					},
					Title = "Vessel Of Infinite Destruction"
				}
			}
		}
	},
	Properties = {
		DPS_Display = { DPS = TowerDPS.Accelerator },
		Description = "Charge a laser and release massive damage at deadly rates!",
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
			Champion = { Icon = 129272736506998, Rarity = Enum2.SkinRarity.Ultimate }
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
		BoundingSize = Vector3.new(0, 0, 0)
	}
}