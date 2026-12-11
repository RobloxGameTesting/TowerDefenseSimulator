local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local TowerDPS = require(ReplicatedStorage.Shared.Modules.TowerDPS)

return {
	Stats = {
		Default = {
			Upgrades = {
				{
					Image = 92740435796975,
					Stats = {
						Cooldown = 0.25,
						Damage = 10,
						Range = 6,
						Attributes = { CritMult = 2 },
						Extras = {},
						Detections = { [Enum2.StatusEffect.HiddenDetection] = true }
					},
					Title = "Sleight of Hands",
					Cost = 1000
				},
				{
					Image = 93224058728799,
					Stats = {
						Range = 6,
						Cooldown = 0.6,
						Damage = 32,
						Extras = {},
						Attributes = { BleedStack = 10, CritMult = 3 },
						Detections = {
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = true,
							FreezeImmune = true,
							StunImmune = true
						}
					},
					Tooltips = {
						{
							ButtonText = "Unlocked <font color=\"rgb(255,185,0)\"><b>Bleed Debuff</b></font>",
							Content = {
								{
									Text = "Stacks 10 bleed per hit, up to 400 max stacks. When max stacks are reached, bleed collapses, dealing all accumulated bleed damage at once."
								},
								{ Text = "Bleed Base Damage: 4 (per stack). Scales with enemy HP." },
								{ Text = "Bleed Tick Rate: 1s" },
								{ Text = "Bleed Collapse Cooldown: 5s" }
							}
						},
						{
							ButtonText = "Upgraded <font color=\"rgb(255,185,0)\"><b>Critical Hit</b></font>",
							Content = {
								{ Text = "Critical Damage Multiplier increased from 2x to 3x." }
							}
						}
					},
					Title = "Bloodlust",
					Cost = 5600
				},
				{
					Image = 102669883500047,
					Stats = {
						Cooldown = 0.55,
						Damage = 40,
						Range = 6,
						Attributes = { BleedStack = 18, CritMult = 4 },
						Detections = {
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = true,
							FreezeImmune = true,
							StunImmune = true
						},
						Extras = {}
					},
					Tooltips = {
						{
							ButtonText = "Upgraded <font color=\"rgb(255,185,0)\"><b>Bleed Debuff</b></font>",
							Content = {
								{ Text = "Bleed Stacks: 10 -> 18 per hit." }
							}
						},
						{
							ButtonText = "Upgraded <font color=\"rgb(255,185,0)\"><b>Critical Hit</b></font>",
							Content = {
								{ Text = "Critical Damage Multiplier increased from 3x to 4x." }
							}
						}
					},
					Title = "Psycho Knife",
					Cost = 11003
				},
				{
					Image = 102686099141752,
					Stats = {
						Range = 6,
						Cooldown = 0.5,
						Damage = 55,
						Extras = {},
						Attributes = { BleedStack = 40, CritMult = 4 },
						Detections = {
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = true,
							StunImmune = true,
							FreezeImmune = true
						}
					},
					Tooltips = {
						{
							ButtonText = "Upgraded <font color=\"rgb(255,185,0)\"><b>Bleed Debuff</b></font>",
							Content = {
								{ Text = "Bleed Stacks: 18 -> 40 per hit." }
							}
						}
					},
					Title = "Ocean Of Blood",
					Cost = 32500
				}
			},
			Defaults = {
				Detections = {},
				Attributes = { SliceAngle = 280, CritChance = 25, CritMult = 2 },
				Extras = {},
				Price = 2400,
				Range = 6,
				Cooldown = 0.3,
				Damage = 8,
				Limit = 8
			}
		}
	},
	Properties = {
		DPS_Display = { DPS = TowerDPS.CriticalChance },
		Description = "Stacks bleed on enemies and deals critical damage every 3rd hit. Upon reaching max stacks, collapses all bleed stacks and deals a massive burst of damage.",
		Role = Enum2.TowerRole.Offense,
		Class = Enum2.TowerType.Ground,
		SkinData = {
			Spooky = { Icon = 87446356234317, Rarity = Enum2.SkinRarity.Event },
			["Spring Time"] = { Icon = 100945870370166, Rarity = Enum2.SkinRarity.Exclusive },
			Jason = { Icon = 80815511240891, Rarity = Enum2.SkinRarity.Event },
			Pirate = { Icon = 0, Rarity = Enum2.SkinRarity.Uncommon }
		},
		Preview = {
			FieldOfView = 60,
			TowerRotation = CFrame.Angles(0, 3.9269908169872414, 0),
			TowerOffset = Vector3.new(0, 0, 0),
			CameraOffset = CFrame.new(0, 0, 6),
			Icon = 85826790424914,
			Thumbnail = 0
		},
		BoundarySize = 1,
		Height = 0,
		Category = Enum2.TowerCategory.Exclusive,
		BoundingSize = Vector3.new(0, 0, 0)
	}
}