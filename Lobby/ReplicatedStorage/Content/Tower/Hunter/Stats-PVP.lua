local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TowerDPS = require(ReplicatedStorage.Shared.Modules.TowerDPS)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Stats = {
		Default = {
			Defaults = {
				Cooldown = 1.7,
				Damage = 20,
				Detections = {
					[Enum2.StatusEffect.FlyingDetection] = true,
					[Enum2.StatusEffect.HiddenDetection] = false,
					[Enum2.StatusEffect.LeadDetection] = false
				},
				Price = 1600,
				Range = 18,
				Limit = 10
			},
			Upgrades = {
				{
					Cost = 750,
					Image = 119704284523896,
					Stats = {
						Attributes = {},
						Cooldown = 1.2,
						Damage = 20,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = true,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = false
						},
						Extras = {},
						Range = 21
					},
					Title = "Faster Hands"
				},
				{
					Cost = 1800,
					Image = 106687452420028,
					Stats = {
						Attributes = { ExtraFlyingDamage = 1.5 },
						Cooldown = 1.2,
						Damage = 34,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = true,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = false
						},
						Extras = {},
						Range = 21
					},
					Title = "Experienced"
				},
				{
					Cost = 6250,
					Image = 104088739843108,
					Stats = {
						Attributes = {},
						Cooldown = 1.2,
						Damage = 83,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = true,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = false
						},
						Extras = {},
						Range = 21
					},
					Title = "Better Gear"
				},
				{
					Cost = 12000,
					Image = 81745083538704,
					Stats = {
						Attributes = {},
						Cooldown = 1.2,
						Damage = 162,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = true,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = false
						},
						Extras = {},
						Range = 24
					},
					Title = "Deadliest Hunter"
				}
			}
		}
	},
	Properties = {
		DPS_Display = { Default = TowerDPS.Default },
		Description = "Deal medium damage to enemies with a rifle.",
		Role = Enum2.TowerRole.Offense,
		Price = { Type = Enum2.CurrencyType.Coins, Value = 200 },
		Class = Enum2.TowerType.Ground,
		SkinData = {
			Halloween = { Icon = 4158020301, Rarity = Enum2.SkinRarity.Exclusive },
			Blue = { Icon = 4592603469, Rarity = Enum2.SkinRarity.Common },
			["Vampire Slayer"] = { Icon = 4088821168, Rarity = Enum2.SkinRarity.Event },
			Ducky = { Icon = 4592603469, Rarity = Enum2.SkinRarity.Common },
			Pirate = { Icon = 4088821168, Rarity = Enum2.SkinRarity.Uncommon }
		},
		Preview = {
			FieldOfView = 60,
			TowerRotation = CFrame.Angles(0, 3.9269908169872414, 0),
			TowerOffset = Vector3.new(0, 0, 0),
			CameraOffset = CFrame.new(0, 0, 6),
			Icon = 8021017740,
			Thumbnail = 0
		},
		Height = 0,
		Category = Enum2.TowerCategory.Starter,
		BoundingSize = Vector3.new(0, 0, 0)
	}
}