local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TowerDPS = require(ReplicatedStorage.Shared.Modules.TowerDPS)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Stats = {
		Default = {
			Defaults = {
				Attributes = {
					BuildTime = 2,
					Buildzone = 4,
					Deadzone = 1,
					MaxUnits = 1,
					SentryShield = false,
					SpawnTime = 1,
					UnitToSend = "Sentry1"
				},
				Cooldown = 1.2,
				Damage = 4,
				Detections = {
					[Enum2.StatusEffect.FlyingDetection] = false,
					[Enum2.StatusEffect.HiddenDetection] = false,
					[Enum2.StatusEffect.LeadDetection] = true
				},
				Limit = 5,
				Price = 700,
				Range = 13
			},
			Upgrades = {
				{
					Cost = 250,
					Image = 4517035597,
					Stats = {
						Attributes = {
							BuildTime = 2,
							Buildzone = 4,
							Deadzone = 1,
							MaxUnits = 1,
							SentryShield = false,
							SpawnTime = 1,
							UnitToSend = "Sentry1"
						},
						Cooldown = 1.2,
						Damage = 6,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = false,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = {},
						Range = 15
					},
					Title = "Precise Calculations"
				},
				{
					Cost = 400,
					Image = 149177741,
					Stats = {
						Attributes = {
							BuildTime = 2,
							Buildzone = 4,
							Deadzone = 1,
							MaxUnits = 2,
							SentryShield = false,
							SpawnTime = 1,
							UnitToSend = "Sentry1"
						},
						Cooldown = 1.2,
						Damage = 6,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = true,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = { "2 Max Units" },
						Range = 17
					},
					Title = "Makeshift Radar"
				},
				{
					Cost = 1800,
					Image = 8998290803,
					Stats = {
						Attributes = {
							BuildTime = 2,
							Buildzone = 4,
							Deadzone = 1,
							MaxUnits = 2,
							SentryShield = false,
							SpawnTime = 1,
							UnitToSend = "Sentry2"
						},
						Cooldown = 1.2,
						Damage = 16,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = true,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = { "Rifle Sentry" },
						Range = 17
					},
					Title = "Auto Converter"
				},
				{
					Cost = 2600,
					Image = 31857714,
					Stats = {
						Attributes = {
							BuildTime = 2,
							Buildzone = 4,
							Deadzone = 1,
							MaxUnits = 2,
							SentryShield = true,
							SpawnTime = 1,
							UnitToSend = "Sentry2"
						},
						Cooldown = 0.75,
						Damage = 20,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = true,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = { "2 Max Units", "Sentry Shield" },
						Range = 20
					},
					Title = "Improved Blueprints"
				},
				{
					Cost = 11500,
					Image = 155526941,
					Stats = {
						Attributes = {
							BuildTime = 2,
							Buildzone = 4,
							Deadzone = 1,
							MaxUnits = 3,
							SentryShield = true,
							SpawnTime = 1,
							UnitToSend = "Sentry3"
						},
						Cooldown = 0.75,
						Damage = 30,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = true,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = { "Minigun Sentry" },
						Range = 20
					},
					Title = "Heavy Construction"
				},
				{
					Cost = 27500,
					Image = 7852911857,
					Stats = {
						Attributes = {
							BuildTime = 2,
							Buildzone = 4,
							Deadzone = 0.5,
							MaxUnits = 3,
							SentryShield = true,
							SpawnTime = 1,
							UnitToSend = "Sentry4"
						},
						Cooldown = 0.6,
						Damage = 48,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = true,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = { "War Machine Sentry", "3 Max Units" },
						Range = 22
					},
					Title = "Illegal Gun Parts"
				}
			}
		}
	},
	Properties = {
		DPS_Display = { ["Gun DPS"] = TowerDPS.Default },
		Description = "Sentry comin' up!",
		Role = Enum2.TowerRole.Defense,
		Price = {
			Type = Enum2.CurrencyType.Gems,
			Value = 4500,
			PreviewText = "REACH LEVEL 60 TO UNLOCK TOWER OR BUY WITH GAMEPASS!",
			Eligible = function(instance)
				local level = instance:WaitForChild("Level", 1)
				return level and level.Value >= 60
			end
		},
		Class = Enum2.TowerType.Ground,
		SkinData = {
			Mechanic = { Icon = 4690285744, Rarity = Enum2.SkinRarity.Legendary },
			Holiday = { Icon = 4690285744, Rarity = Enum2.SkinRarity.Event },
			Ducky = { Icon = 4690285744, Rarity = Enum2.SkinRarity.Legendary },
			Heartbreak = { Icon = 4690285744, Rarity = Enum2.SkinRarity.Legendary },
			["Grave Digger"] = { Icon = 4690285744, Rarity = Enum2.SkinRarity.Event },
			Plushie = { Icon = 4690285744, Rarity = Enum2.SkinRarity.Exclusive },
			Phantom = { Icon = 4690285744, Rarity = Enum2.SkinRarity.Legendary },
			Wikia = { Icon = 4343065951, Rarity = Enum2.SkinRarity.Rare },
			DraxRex = {
				Icon = 18549606104,
				Rarity = Enum2.SkinRarity.Rare,
				DisplayName = "CrazRex"
			},
			Fallen = { Icon = 18950630600, Rarity = Enum2.SkinRarity.Legendary },
			["Dark Frost"] = { Icon = 72967186484602, Rarity = Enum2.SkinRarity.Legendary },
			Beach = { Icon = 70830745549464, Rarity = Enum2.SkinRarity.Rare },
			Ghost = { Icon = 0, Rarity = Enum2.SkinRarity.Legendary }
		},
		Preview = {
			FieldOfView = 60,
			TowerRotation = CFrame.Angles(0, 3.9269908169872414, 0),
			TowerOffset = Vector3.new(0, 0, 0),
			CameraOffset = CFrame.new(0, 0, 6),
			Icon = 9391770231,
			Thumbnail = 0
		},
		Height = 0,
		Level = 60,
		Category = Enum2.TowerCategory.Hardcore,
		BoundingSize = Vector3.new(0, 0, 0)
	}
}