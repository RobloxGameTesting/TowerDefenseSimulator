local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AssassinTooltips = require(script.AssassinTooltips)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local TowerDPS = require(ReplicatedStorage.Shared.Modules.TowerDPS)

return {
	Stats = {
		Default = {
			Defaults = {
				Detections = {},
				Attributes = {
					SliceAngle = 280,
					MaxSwings = 2,
					Whirlwind = false,
					WhirlwindRadius = 6,
					WhirlwindDamageMultiplier = 1,
					KnifeFan = false,
					KnifeFanRadius = 10,
					KnifeFanDamage = 25,
					KnifeFanPierce = 3,
					KnifeFanRange = 10,
					KnifeFanDuration = 0.5
				},
				Price = 300,
				Range = 5.5,
				Cooldown = 0.6,
				Damage = 2
			},
			Upgrades = {
				{
					Image = 111493227843909,
					Stats = { Cooldown = 0.6, Damage = 3, Range = 6.5 },
					Title = "CQC Training",
					Cost = 150
				},
				{
					Image = 92894447316956,
					Stats = {
						Range = 6.5,
						Cooldown = 0.6,
						Damage = 8,
						Attributes = {
							MaxSwings = 3,
							Whirlwind = true,
							WhirlwindDamageMultiplier = 0.75
						},
						Detections = { [Enum2.StatusEffect.HiddenDetection] = true }
					},
					Title = "Advanced Hand to Hand Training",
					Cost = 600,
					Tooltips = { AssassinTooltips.whirlwind({
							unlocked = true,
							baseDamage = 8,
							damageMult = 0.75,
							range = 6
						}) }
				},
				{
					Image = 71356771597575,
					Stats = {
						Cooldown = 0.6,
						Damage = 13,
						Range = 6.5,
						Attributes = { Whirlwind = true, WhirlwindDamageMultiplier = 1 },
						Detections = { [Enum2.StatusEffect.HiddenDetection] = true }
					},
					Title = "Upgraded Blades",
					Cost = 1700,
					Tooltips = { AssassinTooltips.whirlwind({
							baseDamage = 14,
							prevBaseDamage = 6,
							damageMult = 1,
							prevDamageMult = 0.75,
							range = 6
						}) }
				},
				{
					Image = 88526006090438,
					Stats = {
						Range = 7,
						Cooldown = 0.5,
						Damage = 24,
						MaxAmmo = 150,
						Attributes = {
							Whirlwind = true,
							KnifeFan = true,
							WhirlwindDamageMultiplier = 1
						},
						Detections = { [Enum2.StatusEffect.HiddenDetection] = true }
					},
					Title = "Black Ops",
					Cost = 4750,
					Tooltips = {
						AssassinTooltips.knives({
							unlock = true,
							damage = 25,
							range = 10,
							pierce = 3,
							damageRequirement = 150
						}),
						AssassinTooltips.whirlwind({
							baseDamage = 25,
							prevBaseDamage = 14,
							damageMult = 1,
							prevDamageMult = 1,
							range = 7
						})
					}
				}
			}
		}
	},
	Properties = {
		DPS_Display = { DPS = TowerDPS.Whirlwind },
		Description = "Silent but deadly. Clear out enemies with fatal stabs, whirlwind slashes, and throwing knives!",
		Role = Enum2.TowerRole.Offense,
		Class = Enum2.TowerType.Ground,
		Price = { Type = Enum2.CurrencyType.Coins, Value = 800 },
		SkinData = {},
		Preview = {
			FieldOfView = 60,
			TowerRotation = CFrame.Angles(0, 3.9269908169872414, 0),
			TowerOffset = Vector3.new(0, 0, 0),
			CameraOffset = CFrame.new(0, 0, 6),
			Icon = 84825021113385,
			Thumbnail = 0
		},
		BoundarySize = 1,
		Height = 0,
		Category = Enum2.TowerCategory.Intermediate,
		BoundingSize = Vector3.new(0, 0, 0)
	}
}