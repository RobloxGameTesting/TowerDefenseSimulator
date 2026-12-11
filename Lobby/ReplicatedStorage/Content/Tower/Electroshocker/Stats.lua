local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TowerDPS = require(ReplicatedStorage.Shared.Modules.TowerDPS)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Stats = {
		Default = {
			Defaults = {
				Attributes = {
					ChainRange = 10,
					DefenseMelt = 0,
					MaxHits = 2,
					MaxStun = 0.1,
					MinStun = 0.1
				},
				Cooldown = 1.35,
				Damage = 5,
				Detections = {
					[Enum2.StatusEffect.FlyingDetection] = false,
					[Enum2.StatusEffect.HiddenDetection] = false,
					[Enum2.StatusEffect.LeadDetection] = true
				},
				Limit = 7,
				Price = 650,
				Range = 10
			},
			Upgrades = {
				{
					Cost = 275,
					Image = 4675534331,
					Stats = {
						Attributes = {
							ChainRange = 10,
							DefenseMelt = 0,
							MaxHits = 2,
							MaxStun = 0.1,
							MinStun = 0.1
						},
						Cooldown = 1.15,
						Damage = 6,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = false,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = {},
						Range = 12
					},
					Title = "Higher Voltage"
				},
				{
					Cost = 950,
					Image = 3280081327,
					Stats = {
						Attributes = {
							ChainRange = 10,
							DefenseMelt = 0,
							MaxHits = 3,
							MaxStun = 0.1,
							MinStun = 0.1
						},
						Cooldown = 1.15,
						Damage = 8,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = { "Max Hits: 2 -> 3" },
						Range = 13
					},
					Title = "Improved Handling"
				},
				{
					Cost = 2400,
					Image = 4675521746,
					Stats = {
						Attributes = {
							ChainRange = 12.5,
							MaxHits = 3,
							MaxStun = 0.1,
							MinStun = 0.1
						},
						Cooldown = 1.15,
						Damage = 20,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = { "Chain Range: 10 -> 12.5" },
						Range = 13
					},
					Title = "Faraday's Vest"
				},
				{
					Cost = 4000,
					Image = 4675504505,
					Stats = {
						Attributes = {
							ChainRange = 15,
							MaxHits = 4,
							MaxStun = 0.15,
							MinStun = 0.15
						},
						Cooldown = 2.5,
						Damage = 60,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = { "Chain Range: 12.5 -> 15", "Stun Time: 0.1s -> 0.15s", "Max Hits: 3 -> 4" },
						Range = 13
					},
					Title = "Shock Force"
				},
				{
					Cost = 10000,
					Image = 4675504640,
					Stats = {
						Attributes = {
							ChainRange = 15,
							DefenseMelt = 20,
							MaxHits = 6,
							MaxStun = 0.25,
							MinStun = 0.25
						},
						Cooldown = 2.5,
						Damage = 90,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = { "Now Reduces 20% Defense.", "Max Hits: 4 -> 6", "Stun Time: 0.15s -> 0.25s" },
						Range = 15
					},
					Title = "Zeus Cannon"
				}
			}
		}
	},
	Properties = {
		DPS_Display = { DPS = TowerDPS.Default },
		Description = "Zap! An early game tower that stuns enemies and can chain to nearby targets!",
		Role = Enum2.TowerRole.Defense,
		Price = { Type = Enum2.CurrencyType.Coins, Value = 2500 },
		Class = Enum2.TowerType.Ground,
		SkinData = {
			Classic = { Icon = 17744633836, Rarity = Enum2.SkinRarity.Rare },
			Valentines = { Icon = 4690285744, Rarity = Enum2.SkinRarity.Event },
			Bunny = { Icon = 4863544757, Rarity = Enum2.SkinRarity.Event },
			Hazmat = { Icon = 4961735492, Rarity = Enum2.SkinRarity.Common },
			Ghost = { Icon = 4961735492, Rarity = Enum2.SkinRarity.Event },
			Ducky = { Icon = 4961735492, Rarity = Enum2.SkinRarity.Rare },
			Vigilante = { Icon = 4088821168, Rarity = Enum2.SkinRarity.Uncommon },
			Frankenstein = { Icon = 4088821168, Rarity = Enum2.SkinRarity.Event },
			TeeVee = { Icon = 4088821168, Rarity = Enum2.SkinRarity.Legendary },
			["Dark Frost"] = { Icon = 92937669662901, Rarity = Enum2.SkinRarity.Rare },
			Korblox = { Icon = 122538908879439, Rarity = Enum2.SkinRarity.Event },
			Jellyfish = { Icon = 85663070964840, Rarity = Enum2.SkinRarity.Legendary },
			Banned = { Icon = 85663070964840, Rarity = Enum2.SkinRarity.Exclusive },
			Lovestriker = { Icon = 106374635483378, Rarity = Enum2.SkinRarity.Uncommon },
			Easter = { Icon = 85351264477094, Rarity = Enum2.SkinRarity.Rare },
			Beach = { Icon = 85351264477094, Rarity = Enum2.SkinRarity.Uncommon },
			["Black Cat"] = { Icon = 0, Rarity = Enum2.SkinRarity.Rare }
		},
		Preview = {
			FieldOfView = 60,
			TowerRotation = CFrame.Angles(0, 3.9269908169872414, 0),
			TowerOffset = Vector3.new(0, 0, 0),
			CameraOffset = CFrame.new(0, 0, 6),
			Icon = 6883284370,
			Thumbnail = 0
		},
		Height = 0,
		Level = 10,
		Category = Enum2.TowerCategory.Intermediate,
		BoundingSize = Vector3.new(0, 0, 0)
	}
}