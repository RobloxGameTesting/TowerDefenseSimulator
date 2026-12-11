local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TowerDPS = require(ReplicatedStorage.Shared.Modules.TowerDPS)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Stats = {
		Default = {
			Defaults = {
				Cooldown = 3.6,
				Damage = 55,
				Detections = {
					[Enum2.StatusEffect.FlyingDetection] = true,
					[Enum2.StatusEffect.HiddenDetection] = false,
					[Enum2.StatusEffect.LeadDetection] = false
				},
				Price = 2000,
				Range = 22,
				Limit = 10
			},
			Upgrades = {
				{
					Cost = 700,
					Image = 119704284523896,
					Stats = {
						Attributes = {},
						Cooldown = 2.75,
						Damage = 55,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = true,
							[Enum2.StatusEffect.HiddenDetection] = false,
							[Enum2.StatusEffect.LeadDetection] = false
						},
						Extras = {},
						Range = 22
					},
					Title = "Quickscope"
				},
				{
					Cost = 2850,
					Image = 106687452420028,
					Stats = {
						Attributes = { ExtraFlyingDamage = 1.25 },
						Cooldown = 2.75,
						Damage = 110,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = true,
							[Enum2.StatusEffect.HiddenDetection] = false,
							[Enum2.StatusEffect.LeadDetection] = false
						},
						Extras = { "Deals Extra Damage to Flying Enemies!", "Flying Damage Multiplier: 1.25" },
						Range = 25
					},
					Title = "Survivalist's Kit"
				},
				{
					Cost = 9400,
					Image = 104088739843108,
					Stats = {
						Attributes = { ExtraFlyingDamage = 1.35 },
						Cooldown = 2.25,
						Damage = 200,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = true,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = false
						},
						Extras = { "Flying Damage Multiplier: 1.25 -> 1.35", "" },
						Range = 25
					},
					Title = "Sharp Shooter"
				},
				{
					Cost = 17500,
					Image = 81745083538704,
					Stats = {
						Attributes = { ExtraFlyingDamage = 1.5 },
						Cooldown = 2,
						Damage = 270,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = true,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = false
						},
						Extras = { "Flying Damage Multiplier: 1.35 -> 1.5", "" },
						Range = 30
					},
					Title = "Hunter In The Night"
				}
			}
		}
	},
	Properties = {
		DPS_Display = { Default = TowerDPS.Default },
		Description = "Deals high damage at a slow firerate. Great for taking down slow, strong enemies.",
		Role = Enum2.TowerRole.Offense,
		Price = { Type = Enum2.CurrencyType.Coins, Value = 1000 },
		Class = Enum2.TowerType.Ground,
		SkinData = {
			Halloween = { Icon = 4158020301, Rarity = Enum2.SkinRarity.Exclusive },
			Blue = { Icon = 4592603469, Rarity = Enum2.SkinRarity.Common },
			["Vampire Slayer"] = { Icon = 4088821168, Rarity = Enum2.SkinRarity.Event },
			Ducky = { Icon = 4592603469, Rarity = Enum2.SkinRarity.Common },
			Pirate = { Icon = 4088821168, Rarity = Enum2.SkinRarity.Uncommon },
			["Scuba Ops"] = { Icon = 113904854919814, Rarity = Enum2.SkinRarity.Rare }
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
		Category = Enum2.TowerCategory.Intermediate,
		BoundingSize = Vector3.new(0, 0, 0)
	}
}