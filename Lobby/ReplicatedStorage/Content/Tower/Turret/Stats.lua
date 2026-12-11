local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TowerDPS = require(ReplicatedStorage.Shared.Modules.TowerDPS)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Stats = {
		Default = {
			Defaults = {
				Cooldown = 0.4,
				Damage = 20,
				Detections = {
					[Enum2.StatusEffect.FlyingDetection] = false,
					[Enum2.StatusEffect.HiddenDetection] = true,
					[Enum2.StatusEffect.LeadDetection] = false
				},
				Limit = 3,
				Price = 7750,
				Range = 19
			},
			Upgrades = {
				{
					Cost = 3750,
					Image = 149177741,
					Stats = {
						Attributes = {},
						Cooldown = 0.4,
						Damage = 28,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = {},
						Range = 19
					},
					Title = "Stronger Ammunition"
				},
				{
					Cost = 7500,
					Image = 149177741,
					Stats = {
						Attributes = {},
						Cooldown = 0.26,
						Damage = 28,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = {},
						Range = 22
					},
					Title = "Radar"
				},
				{
					Cost = 20000,
					Image = 3584258139,
					Stats = {
						Attributes = {},
						Cooldown = 0.16,
						Damage = 35,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = {},
						Range = 22
					},
					Title = "Dual Turret"
				},
				{
					Cost = 35000,
					Image = 3584280869,
					Stats = {
						Attributes = {},
						Cooldown = 0.16,
						Damage = 57,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = {},
						Range = 24
					},
					Title = "Even Heavier Ammo"
				},
				{
					Cost = 65000,
					Image = 3584258608,
					Stats = {
						Attributes = {},
						Cooldown = 0.12,
						Damage = 68,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = {},
						Range = 27
					},
					Title = "XR-200 Turret"
				}
			}
		}
	},
	Properties = {
		DPS_Display = { Default = TowerDPS.Default },
		Description = "A high cost, high range tower with incredible late game performance.",
		Role = Enum2.TowerRole.Defense,
		Price = {
			Type = Enum2.CurrencyType.Free,
			PreviewText = "REACH LEVEL 50 TO UNLOCK TOWER!",
			Eligible = function(instance)
				local level = instance:WaitForChild("Level", 1)
				return level and level.Value >= 50
			end
		},
		Gamepass = { Id = 6935538, Value = 800 },
		Class = Enum2.TowerType.Ground,
		SkinData = {
			XR500 = { Icon = 88505927728819, Rarity = Enum2.SkinRarity.Legendary },
			XR300 = { Icon = 107330122678487, Rarity = Enum2.SkinRarity.Rare },
			Crossbow = { Icon = 114313678039848, Rarity = Enum2.SkinRarity.Event },
			Jetski = { Icon = 135352734380419, Rarity = Enum2.SkinRarity.Legendary },
			Grinch = { Icon = 113374387596411, Rarity = Enum2.SkinRarity.Rare },
			Bunny = { Icon = 71461649328033, Rarity = Enum2.SkinRarity.Common }
		},
		Preview = {
			FieldOfView = 60,
			TowerRotation = CFrame.Angles(0, 3.9269908169872414, 0),
			TowerOffset = Vector3.new(0, 0.25, 0),
			CameraOffset = CFrame.new(0, 0, 6),
			Icon = 98957331113953,
			Thumbnail = 0
		},
		BoundarySize = 2,
		Height = 0,
		Category = Enum2.TowerCategory.Advanced,
		BoundingSize = Vector3.new(0, 0, 0)
	}
}