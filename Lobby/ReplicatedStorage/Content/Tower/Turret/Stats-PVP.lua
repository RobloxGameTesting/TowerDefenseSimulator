local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TowerDPS = require(ReplicatedStorage.Shared.Modules.TowerDPS)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Stats = {
		Default = {
			Defaults = {
				Cooldown = 0.35,
				Damage = 10,
				Detections = {
					[Enum2.StatusEffect.FlyingDetection] = false,
					[Enum2.StatusEffect.HiddenDetection] = false,
					[Enum2.StatusEffect.LeadDetection] = false
				},
				Limit = 5,
				Price = 4000,
				Range = 16.5
			},
			Upgrades = {
				{
					Cost = 1000,
					Image = 149177741,
					Stats = {
						Attributes = {},
						Cooldown = 0.3,
						Damage = 10,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = false
						},
						Extras = {},
						Range = 21
					},
					Title = "Radar"
				},
				{
					Cost = 2750,
					Image = 149177741,
					Stats = {
						Attributes = {},
						Cooldown = 0.3,
						Damage = 14,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = {},
						Range = 21
					},
					Title = "Stronger Ammunition"
				},
				{
					Cost = 9000,
					Image = 3584258139,
					Stats = {
						Attributes = {},
						Cooldown = 0.15,
						Damage = 13,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = {},
						Range = 23
					},
					Title = "Dual Turret"
				},
				{
					Cost = 20000,
					Image = 3584280869,
					Stats = {
						Attributes = {},
						Cooldown = 0.15,
						Damage = 27,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = {},
						Range = 24.5
					},
					Title = "Even Heavier Ammo"
				},
				{
					Cost = 42500,
					Image = 3584258608,
					Stats = {
						Attributes = {},
						Cooldown = 0.12,
						Damage = 44,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = {},
						Range = 26.5
					},
					Title = "XR-200 Turret"
				}
			}
		}
	},
	Properties = {
		DPS_Display = { Default = TowerDPS.Default },
		Description = "Shoots extremely strong bullets and chews bosses.",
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
			Jetski = { Icon = 135352734380419, Rarity = Enum2.SkinRarity.Legendary }
		},
		Preview = {
			FieldOfView = 60,
			TowerRotation = CFrame.Angles(0, 3.9269908169872414, 0),
			TowerOffset = Vector3.new(0, 0.25, 0),
			CameraOffset = CFrame.new(0, 0, 6),
			Icon = 6883316595,
			Thumbnail = 0
		},
		BoundarySize = 2,
		Height = 0,
		Category = Enum2.TowerCategory.Advanced,
		BoundingSize = Vector3.new(0, 0, 0)
	}
}