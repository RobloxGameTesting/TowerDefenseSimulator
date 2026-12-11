local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TowerDPS = require(ReplicatedStorage.Shared.Modules.TowerDPS)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Stats = {
		Default = {
			Upgrades = {
				{
					Image = 3280081327,
					Stats = { Cooldown = 4, Damage = 12 },
					Title = "Faster Reloading",
					Cost = 200
				},
				{
					Image = 3280367022,
					Stats = {
						Detections = { [Enum2.StatusEffect.HiddenDetection] = true },
						Damage = 25,
						Range = 30
					},
					Title = "Geared Up",
					Cost = 750
				},
				{
					Image = 3280367963,
					Stats = {
						Range = 35,
						Detections = { [Enum2.StatusEffect.LeadDetection] = true },
						Cooldown = 4,
						Damage = 60
					},
					Title = "Frontlines Sniping",
					Cost = 2000
				},
				{
					Image = 3280368786,
					Stats = { Range = 45, Cooldown = 3.2, Damage = 100 },
					Title = "Spec Ops",
					Cost = 5000
				}
			},
			Defaults = {
				Detections = {
					[Enum2.StatusEffect.FlyingDetection] = true,
					[Enum2.StatusEffect.HiddenDetection] = false,
					StunImmune = true
				},
				Price = 450,
				Range = 28,
				Cooldown = 5,
				Damage = 10
			}
		}
	},
	Properties = {
		DPS_Display = { Default = TowerDPS.Default },
		Description = "Shoot enemies from large distances. One of the starter towers.",
		Role = Enum2.TowerRole.Defense,
		Price = { Type = Enum2.CurrencyType.Coins, Value = 50 },
		Class = Enum2.TowerType.Cliff,
		SkinData = {
			Valentines = { Icon = 4863371866, Rarity = Enum2.SkinRarity.Common },
			Blue = { Icon = 4863372115, Rarity = Enum2.SkinRarity.Common },
			Bunny = { Icon = 4863374697, Rarity = Enum2.SkinRarity.Event },
			Ghillie = { Icon = 4863371676, Rarity = Enum2.SkinRarity.Common },
			Red = { Icon = 4863371468, Rarity = Enum2.SkinRarity.Common },
			Ducky = { Icon = 4863374697, Rarity = Enum2.SkinRarity.Common },
			Silent = { Icon = 4863374697, Rarity = Enum2.SkinRarity.Common },
			Davinchi = { Icon = 4863374697, Rarity = Enum2.SkinRarity.Event },
			Redemption = { Icon = 4863374697, Rarity = Enum2.SkinRarity.Uncommon },
			["Frost Legion"] = { Icon = 93332491661008, Rarity = Enum2.SkinRarity.Common },
			Shrimp = { Icon = 139661519405754, Rarity = Enum2.SkinRarity.Common }
		},
		Preview = {
			FieldOfView = 60,
			TowerRotation = CFrame.Angles(0, 3.9269908169872414, 0),
			TowerOffset = Vector3.new(0, 0.75, 0),
			CameraOffset = CFrame.new(0, 0, 6),
			Icon = 9391771210,
			Thumbnail = 0
		},
		Height = 0,
		Category = Enum2.TowerCategory.Starter,
		BoundingSize = Vector3.new(0, 0, 0),
		BoundarySize = 1.25
	}
}