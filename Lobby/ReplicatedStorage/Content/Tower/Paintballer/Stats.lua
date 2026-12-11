local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local TowerDPS = require(ReplicatedStorage.Shared.Modules.TowerDPS)

return {
	Stats = {
		Default = {
			Defaults = {
				Price = 200,
				Range = 8,
				Cooldown = 0.6,
				Damage = 1,
				Detections = {
					[Enum2.StatusEffect.FlyingDetection] = false,
					[Enum2.StatusEffect.HiddenDetection] = true,
					[Enum2.StatusEffect.LeadDetection] = false
				}
			},
			Upgrades = {
				{
					Title = "Heavier Paintballs",
					Image = 79045443295157,
					Cost = 150,
					Stats = { Range = 8, Damage = 2 }
				},
				{
					Title = "Splattering Paintballs",
					Image = 79769037423037,
					Cost = 550,
					Stats = {
						Range = 9,
						Cooldown = 0.4,
						Damage = 2,
						Attributes = { ExplosionRadius = 3 },
						Detections = { [Enum2.StatusEffect.LeadDetection] = true }
					},
					Tooltips = {
						{
							ButtonText = "Unlocks <font color=\"rgb(255,185,0)\"><b>Splattering Paintballs</b></font>",
							Content = {
								{ Text = "Paintballs now explode on impact, dealing area damage" },
								{ Text = "Explosion Radius: 3" }
							}
						}
					}
				},
				{
					Title = "Revealing Paintballs",
					Image = 136759859588467,
					Cost = 850,
					Stats = {
						Range = 9,
						Cooldown = 0.4,
						Damage = 4,
						Attributes = { DefenseMelt = 2.5, MaxDefenseMelt = 10, RevealDuration = 3 },
						Detections = { [Enum2.StatusEffect.HiddenExposed] = true }
					},
					Tooltips = {
						{
							ButtonText = "Unlocks <font color=\"rgb(255,185,0)\"><b>Revealing Paintballs</b></font>",
							Content = {
								{ Text = "Paintballs reveal hidden enemies for 3s" },
								{ Text = "Defense Melt: 2.5% per hit, 10% max" }
							}
						}
					}
				},
				{
					Title = "Extreme Paintballs",
					Image = 82819563648491,
					Cost = 1250,
					Stats = {
						Range = 10,
						Cooldown = 0.25,
						Damage = 4,
						Attributes = { ExplosionRadius = 3.5 }
					},
					Tooltips = {
						{
							ButtonText = "Upgraded <font color=\"rgb(255,185,0)\"><b>Paintballs</b></font>",
							Content = {
								{ Text = "Explosion Radius: 3 > 3.5" }
							}
						}
					}
				},
				{
					Title = "Maximum Paintballs",
					Image = 111051551565112,
					Cost = 1850,
					Stats = {
						Range = 10,
						Cooldown = 0.25,
						Damage = 6,
						Attributes = {
							DefenseMelt = 3,
							MaxDefenseMelt = 15,
							RevealDuration = 6,
							ExplosionRadius = 3.5
						}
					},
					Tooltips = {
						{
							ButtonText = "Upgraded <font color=\"rgb(255,185,0)\"><b>Paintballs</b></font>",
							Content = {
								{ Text = "Hidden Reveal Duration: 3s > 6s" },
								{ Text = "Defense Melt: 2.5% > 3% per hit" },
								{ Text = "Max Defense Melt: 10% > 15%" }
							}
						}
					}
				}
			}
		}
	},
	Properties = {
		DPS_Display = { DPS = TowerDPS.Default },
		Description = "Splat! Fire paintballs that melt enemy defense and reveal hidden enemies.",
		Role = Enum2.TowerRole.Offense,
		Price = { Type = Enum2.CurrencyType.Coins, Value = 100 },
		Class = Enum2.TowerType.Ground,
		SkinData = {
			Green = { Icon = 17766383428, Rarity = Enum2.SkinRarity.Common },
			Red = { Icon = 4863572920, Rarity = Enum2.SkinRarity.Common },
			Bunny = { Icon = 4863573120, Rarity = Enum2.SkinRarity.Event }
		},
		Preview = {
			FieldOfView = 60,
			TowerRotation = CFrame.Angles(0, 2.6179938779914944, 0),
			TowerOffset = Vector3.new(0, 0, 0),
			CameraOffset = CFrame.new(0, 0, 6),
			Icon = 6062424209,
			Thumbnail = 0
		},
		BoundarySize = 1.25,
		Height = 0,
		Category = Enum2.TowerCategory.Starter,
		BoundingSize = Vector3.new(0, 0, 0)
	}
}