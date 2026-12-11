local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TowerDPS = require(ReplicatedStorage.Shared.Modules.TowerDPS)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Stats = {
		Default = {
			Defaults = {
				Attributes = {
					CanCluster = false,
					ClusterCount = 3,
					ClusterDamage = 15,
					ClusterRadius = 5,
					ClusterOffset = Vector3.new(0, 0, 6),
					ExplosionRadius = 5
				},
				Cooldown = 4,
				Damage = 15,
				Detections = {
					[Enum2.StatusEffect.FlyingDetection] = true,
					[Enum2.StatusEffect.HiddenDetection] = false,
					[Enum2.StatusEffect.LeadDetection] = true,
					StunImmune = true
				},
				Limit = 4,
				Price = 1000,
				Range = 24
			},
			Upgrades = {
				{
					Cost = 500,
					Image = 4538447265,
					Stats = {
						Attributes = {
							CanCluster = false,
							ClusterCount = 3,
							ClusterDamage = 15,
							ClusterRadius = 5,
							ExplosionRadius = 5
						},
						Cooldown = 2.75,
						Damage = 15,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = true,
							[Enum2.StatusEffect.HiddenDetection] = false,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = {},
						Range = 27
					},
					Title = "Improved Handling"
				},
				{
					Cost = 2250,
					Image = 4538447347,
					Stats = {
						Attributes = {
							CanCluster = false,
							ClusterCount = 3,
							ClusterDamage = 15,
							ClusterRadius = 5,
							ExplosionRadius = 7
						},
						Cooldown = 2.75,
						Damage = 35,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = true,
							[Enum2.StatusEffect.HiddenDetection] = false,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = { "Explosion Radius: 5.5 -> 7" },
						Range = 27
					},
					Title = "Upgraded Armaments"
				},
				{
					Cost = 4250,
					Image = 4538447424,
					Stats = {
						Attributes = {
							CanCluster = false,
							ClusterCount = 3,
							ClusterDamage = 15,
							ClusterRadius = 5,
							ExplosionRadius = 8.5
						},
						Cooldown = 2.75,
						Damage = 65,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = true,
							[Enum2.StatusEffect.HiddenDetection] = false,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = { "Explosion Radius: 7 -> 8.5" },
						Range = 30
					},
					Title = "Bigger Cannon"
				},
				{
					Cost = 13500,
					Image = 4538447493,
					Stats = {
						Attributes = {
							CanCluster = true,
							ClusterCount = 4,
							ClusterDamage = 30,
							ClusterRadius = 5,
							ExplosionRadius = 8.5
						},
						Cooldown = 2.75,
						Damage = 100,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = true,
							[Enum2.StatusEffect.HiddenDetection] = false,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = {},
						Range = 34
					},
					Tooltips = {
						{
							ButtonText = "Unlock <font color=\"rgb(255,185,0)\"><b>Cluster Bombs</b></font>",
							Content = {
								{ Text = "Cluster Count: 4" },
								{ Text = "Cluster Damage: 30" },
								{ Text = "Cluster Explosion Radius: 5" }
							}
						}
					},
					Title = "Loaded Warhead"
				},
				{
					Cost = 30000,
					Image = 4538447579,
					Stats = {
						Attributes = {
							CanCluster = true,
							ClusterCount = 6,
							ClusterDamage = 40,
							ClusterRadius = 5,
							ExplosionRadius = 9
						},
						Cooldown = 2.75,
						Damage = 235,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = true,
							[Enum2.StatusEffect.HiddenDetection] = false,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = { "Explosion Radius: 8.5 -> 9", "Mushroom Cloud" },
						Range = 34
					},
					Tooltips = {
						{
							ButtonText = "Upgraded <font color=\"rgb(255,185,0)\"><b>Cluster Bombs</b></font>",
							Content = {
								{ Text = "Cluster Count: 4 -> 6" },
								{ Text = "Cluster Damage: 30 -> 40" }
							}
						}
					},
					Title = "City Buster"
				}
			}
		}
	},
	Properties = {
		DPS_Display = { DPS = TowerDPS.Default, ["Cluster DPS"] = TowerDPS.Cluster },
		Description = "Rain fire from above! Deals extremely high splash damage and releases cluster bombs on impact at higher levels.",
		Role = Enum2.TowerRole.Defense,
		Price = {
			Type = Enum2.CurrencyType.Free,
			PreviewText = "REACH LEVEL 75 TO UNLOCK TOWER!",
			Eligible = function(instance)
				local level = instance:WaitForChild("Level", 1)
				return level and level.Value >= 75
			end
		},
		Gamepass = { Id = 7838041, Value = 700 },
		Class = Enum2.TowerType.Cliff,
		SkinData = {
			Bunny = { Icon = 4863584523, Rarity = Enum2.SkinRarity.Event },
			Eclipse = { Icon = 4088821168, Rarity = Enum2.SkinRarity.Event },
			Ducky = { Icon = 4088821168, Rarity = Enum2.SkinRarity.Rare },
			Vigilante = { Icon = 4088821168, Rarity = Enum2.SkinRarity.Rare },
			Pirate = { Icon = 4088821168, Rarity = Enum2.SkinRarity.Rare },
			Defender = { Icon = 4088821168, Rarity = Enum2.SkinRarity.Event },
			Baseball = { Icon = 18549606696, Rarity = Enum2.SkinRarity.Rare },
			Fallen = { Icon = 18835927281, Rarity = Enum2.SkinRarity.Legendary },
			Frost = { Icon = 119613427526708, Rarity = Enum2.SkinRarity.Legendary },
			["Dark Frost"] = { Icon = 75806838714392, Rarity = Enum2.SkinRarity.Rare },
			["Mecha Ducky"] = { Icon = 70538066358366, Rarity = Enum2.SkinRarity.Uncommon },
			Festive = { Icon = 136233614646067, Rarity = Enum2.SkinRarity.Rare },
			Krampus = { Icon = 97777281334671, Rarity = Enum2.SkinRarity.Rare },
			Valentines = { Icon = 133447641741866, Rarity = Enum2.SkinRarity.Rare },
			Beach = { Icon = 0, Rarity = Enum2.SkinRarity.Uncommon },
			Solar = {
				DisplayName = "Sun",
				Icon = 82453810120501,
				Rarity = Enum2.SkinRarity.Legendary
			}
		},
		Preview = {
			FieldOfView = 60,
			TowerRotation = CFrame.Angles(0, 3.9269908169872414, 0),
			TowerOffset = Vector3.new(0, 0.25, 0),
			CameraOffset = CFrame.new(0, 0, 6),
			Icon = 6883297964,
			Thumbnail = 0
		},
		Height = 0,
		Category = Enum2.TowerCategory.Advanced,
		BoundarySize = 1.5,
		BoundingSize = Vector3.new(0, 0, 0)
	}
}