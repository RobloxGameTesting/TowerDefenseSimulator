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
					Deadzone = 1.5,
					MaxUnits = 1,
					SentryShield = false,
					SpawnTime = 1,
					UnitToSend = "Sentry1"
				},
				Cooldown = 1.4,
				Damage = 4,
				Detections = {
					[Enum2.StatusEffect.FlyingDetection] = true,
					[Enum2.StatusEffect.HiddenDetection] = false,
					[Enum2.StatusEffect.LeadDetection] = true
				},
				Limit = 6,
				Price = 600,
				Range = 13
			},
			Upgrades = {
				{
					Cost = 325,
					Image = 4517035597,
					Stats = {
						Attributes = {
							BuildTime = 2,
							Buildzone = 4,
							Deadzone = 1.5,
							MaxUnits = 1,
							SentryShield = false,
							SpawnTime = 1,
							UnitToSend = "Sentry1"
						},
						Cooldown = 1.2,
						Damage = 6,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = true,
							[Enum2.StatusEffect.HiddenDetection] = false,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = {},
						Range = 16
					},
					Title = "Precise Calculations"
				},
				{
					Cost = 900,
					Image = 149177741,
					Stats = {
						Attributes = {
							BuildTime = 2,
							Buildzone = 4,
							Deadzone = 1.5,
							MaxUnits = 1,
							SentryShield = false,
							SpawnTime = 1,
							UnitToSend = "Sentry2"
						},
						Cooldown = 1.2,
						Damage = 10,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = true,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = {},
						Range = 18
					},
					Tooltips = {
						{
							ButtonText = "Unlocked <font color=\"rgb(255,185,0)\"><b>Rifle Sentry</b></font>",
							Header = "Sentry Upgrade",
							Content = {
								{ Text = "Max Units: 1" },
								{ Text = "Scrap Cost: 32" },
								{ Text = "Health: 400" },
								{ Text = "Range: 20" },
								{ Text = "Cooldown: 0.2s" },
								{ Text = "Damage: 1" },
								{ Text = "Lifespan: 30s" },
								{ Text = "Detects hidden enemies" }
							}
						}
					},
					Title = "Makeshift Radar"
				},
				{
					Cost = 2077,
					Image = 8998290803,
					Stats = {
						Attributes = {
							BuildTime = 2,
							Buildzone = 4,
							Deadzone = 1.5,
							MaxUnits = 2,
							SentryShield = false,
							SpawnTime = 1,
							UnitToSend = "Sentry2"
						},
						Cooldown = 1,
						Damage = 20,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = true,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = {},
						Range = 18
					},
					Tooltips = {
						{
							ButtonText = "Extra <font color=\"rgb(255,185,0)\"><b>Sentry</b></font>",
							Header = "Sentry Upgrade",
							Content = {
								{ Text = "Max Units: 2" }
							}
						}
					},
					Title = "Auto Converter"
				},
				{
					Cost = 6250,
					Image = 155526941,
					Stats = {
						Attributes = {
							BuildTime = 2,
							Buildzone = 3,
							Deadzone = 1.5,
							MaxUnits = 2,
							SentryShield = false,
							SpawnTime = 1,
							UnitToSend = "Sentry3"
						},
						Cooldown = 0.9,
						Damage = 33,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = true,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = {},
						Range = 21
					},
					Tooltips = {
						{
							ButtonText = "Unlocked <font color=\"rgb(255,185,0)\"><b>Minigun Sentry</b></font>",
							Header = "Sentry Upgrade",
							Content = {
								{ Text = "Max Units: 2" },
								{ Text = "Scrap Cost: 150" },
								{ Text = "Health: 750" },
								{ Text = "Range: 22" },
								{ Text = "Cooldown: 0.15s" },
								{ Text = "Damage: 3" },
								{ Text = "Lifespan: 45s" },
								{ Text = "Detects hidden enemies" }
							}
						}
					},
					Title = "Heavy Construction"
				},
				{
					Cost = 12500,
					Image = 31857714,
					Stats = {
						Attributes = {
							BuildTime = 2,
							Buildzone = 3,
							Deadzone = 1.5,
							MaxUnits = 3,
							SentryShield = true,
							SpawnTime = 1,
							UnitToSend = "Sentry3"
						},
						Cooldown = 0.75,
						Damage = 80,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = true,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = {},
						Range = 21
					},
					Tooltips = {
						{
							ButtonText = "Upgraded <font color=\"rgb(255,185,0)\"><b>Sentries</b></font>",
							Header = "Sentry Upgrade",
							Content = {
								{ Text = "Max Units: 3" },
								{ Text = "Sentries are now shielded" }
							}
						}
					},
					Title = "Improved Blueprints"
				},
				{
					Cost = 32500,
					Image = 7852911857,
					Stats = {
						Attributes = {
							BuildTime = 2,
							Buildzone = 2,
							Deadzone = 1.5,
							MaxUnits = 4,
							SentryShield = true,
							SpawnTime = 1,
							UnitToSend = "Sentry4"
						},
						Cooldown = 0.6,
						Damage = 90,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = true,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = {},
						Range = 22.5
					},
					Tooltips = {
						{
							ButtonText = "<font color=\"rgb(255,185,0)\"><b>WAR MACHINE SENTRIES</b></font>",
							Header = "Sentry Upgrade",
							Content = {
								{ Text = "Max Units: 4" },
								{ Text = "Scrap Cost: 340" },
								{ Text = "Health: 1000" },
								{ Text = "Range: 24" },
								{ Text = "Cooldown: 0.125s" },
								{ Text = "Damage: 3" },
								{ Text = "Explosive Damage: 75" },
								{ Text = "Missile Cooldown: 4s" },
								{ Text = "Explosion Radius: 3" },
								{ Text = "Lifespan: 60s" },
								{ Text = "Hidden Detection" }
							}
						}
					},
					Title = "Illegal Gun Parts"
				}
			}
		}
	},
	Properties = {
		DPS_Display = { ["Gun DPS"] = TowerDPS.Default },
		Description = "Sentry comin' up! A Jack of All Trades tower that builds up scrap to deploy powerful sentry turrets.",
		Role = Enum2.TowerRole.Defense,
		Price = {
			Type = Enum2.CurrencyType.Gems,
			Value = 4500,
			PreviewText = "REACH LEVEL 50 TO UNLOCK TOWER OR BUY WITH GAMEPASS!",
			Eligible = function(instance)
				local level = instance:WaitForChild("Level", 1)
				return level and level.Value >= 50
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
			Ghost = { Icon = 0, Rarity = Enum2.SkinRarity.Legendary },
			Springtime = { Icon = 122286021659066, Rarity = Enum2.SkinRarity.Rare },
			Bunny = { Icon = 132321390608519, Rarity = Enum2.SkinRarity.Legendary },
			["Scuba Ops"] = { Icon = 0, Rarity = Enum2.SkinRarity.Rare },
			Eclipse = { Icon = 130468606866235, Rarity = Enum2.SkinRarity.Uncommon }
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