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
					KnifeFanDamage = 60,
					KnifeFanPierce = 3,
					KnifeFanRange = 10,
					KnifeFanDuration = 0.5
				},
				Price = 300,
				Range = 6,
				Cooldown = 0.6,
				Damage = 3
			},
			Upgrades = {
				{
					Image = 111493227843909,
					Stats = { Cooldown = 0.5, Damage = 6, Range = 6 },
					Title = "CQC Training",
					Cost = 450
				},
				{
					Image = 92894447316956,
					Stats = {
						Range = 6,
						Cooldown = 0.5,
						Damage = 9,
						Attributes = {
							MaxSwings = 3,
							Whirlwind = true,
							WhirlwindDamageMultiplier = 1
						},
						Detections = {
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = true
						}
					},
					Title = "Umbral Tempest",
					Cost = 625,
					Tooltips = { AssassinTooltips.whirlwind({
							unlocked = true,
							baseDamage = 9,
							damageMult = 1,
							range = 6
						}) }
				},
				{
					Image = 71356771597575,
					Stats = {
						Cooldown = 0.35,
						Damage = 16,
						Range = 6,
						Attributes = { Whirlwind = true, WhirlwindDamageMultiplier = 1 },
						Detections = { [Enum2.StatusEffect.HiddenDetection] = true }
					},
					Title = "Ascended Shadow",
					Cost = 2000,
					Tooltips = { AssassinTooltips.whirlwind({
							baseDamage = 16,
							prevBaseDamage = 9,
							damageMult = 1,
							prevDamageMult = 1,
							prevRange = 6,
							range = 6.5
						}) }
				},
				{
					Image = 88526006090438,
					Stats = {
						Range = 6.5,
						Cooldown = 0.35,
						Damage = 35,
						MaxAmmo = 500,
						Attributes = {
							Whirlwind = true,
							KnifeFan = true,
							WhirlwindDamageMultiplier = 1,
							WhirlwindRadius = 6.5
						},
						Detections = { [Enum2.StatusEffect.HiddenDetection] = true }
					},
					Title = "Death Arms Ninja",
					Cost = 6800,
					Tooltips = {
						AssassinTooltips.knives({
							unlock = true,
							damage = 60,
							range = 10,
							pierce = 3,
							damageRequirement = 500
						}),
						AssassinTooltips.whirlwind({
							baseDamage = 35,
							prevBaseDamage = 16,
							damageMult = 1,
							prevDamageMult = 1,
							range = 6.5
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
		SkinData = {
			["Saber Tooth Tiger"] = { Icon = 113919822910484, Rarity = Enum2.SkinRarity.Uncommon },
			Actor = { Icon = 113885593873689, Rarity = Enum2.SkinRarity.Common },
			SciBunny = { Icon = 112640675140633, Rarity = Enum2.SkinRarity.Rare },
			Crew = { Icon = 113919822910484, Rarity = Enum2.SkinRarity.Exclusive },
			Pumpkin = { Icon = 0, Rarity = Enum2.SkinRarity.Uncommon },
			Butcher = { Icon = 0, Rarity = Enum2.SkinRarity.Uncommon }
		},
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