local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TowerDPS = require(ReplicatedStorage.Shared.Modules.TowerDPS)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Stats = {
		Default = {
			Defaults = {
				Attributes = {
					PistolCrookSpawnTime = 45,
					BackupCallTime = 1.5,
					PistolCrookCap = 10,
					TommyCrookCap = 3
				},
				Cooldown = 0.9,
				Damage = 12,
				Detections = {
					[Enum2.StatusEffect.FlyingDetection] = false,
					[Enum2.StatusEffect.HiddenDetection] = false,
					[Enum2.StatusEffect.LeadDetection] = false
				},
				Limit = 5,
				Price = 2250,
				Range = 16.5
			},
			Upgrades = {
				{
					Cost = 1500,
					Image = 3032133716,
					Stats = {
						Attributes = { PistolCrookSpawnTime = 40 },
						Detections = { [Enum2.StatusEffect.FlyingDetection] = true },
						Extras = {},
						Cooldown = 0.6,
						Damage = 16,
						Range = 16.5
					},
					Title = "Quick Getaway"
				},
				{
					Cost = 2750,
					Image = 3444643559,
					Stats = {
						Attributes = { DoublePistolCrooks = true },
						Extras = { "2 Pistol Crooks spawn at a time." },
						Cooldown = 0.6,
						Damage = 23,
						Detections = { [Enum2.StatusEffect.HiddenDetection] = true },
						Range = 19
					},
					Title = "Double Trouble"
				},
				{
					Cost = 14000,
					Image = 3838914605,
					Stats = {
						Attributes = { TommyCrookSpawnTime = 32.5, PistolCrookSpawnTime = 40 },
						Cooldown = 0.2,
						Damage = 23,
						Extras = { "Tommy Crooks (32.5s Spawn Time)", "5 Damage, 0.2 Firerate, 175 Health" },
						Range = 22
					},
					Title = "Tommy Goons"
				},
				{
					Cost = 47500,
					Image = 3444644903,
					Stats = {
						Attributes = {
							TommyDrum = true,
							TommyCrookSpawnTime = 32.5,
							PistolCrookSpawnTime = 40
						},
						Cooldown = 0.12,
						Damage = 38,
						Extras = { "Upgraded Tommy Crooks", "5 Damage, 0.12 Firerate, 275 Health" },
						Range = 22
					},
					Title = "The Godfather"
				}
			}
		},
		Golden = {
			Defaults = {
				Attributes = {
					PistolCrookSpawnTime = 45,
					BackupCallTime = 1.5,
					PistolCrookCap = 10,
					TommyCrookCap = 3
				},
				Cooldown = 0.8,
				Damage = 12,
				Detections = {
					[Enum2.StatusEffect.FlyingDetection] = false,
					[Enum2.StatusEffect.HiddenDetection] = false,
					[Enum2.StatusEffect.LeadDetection] = false
				},
				Limit = 5,
				Price = 2400,
				Range = 16.5
			},
			Upgrades = {
				{
					Cost = 1600,
					Image = 3032133716,
					Stats = {
						Attributes = { PistolCrookSpawnTime = 45 },
						Detections = { [Enum2.StatusEffect.FlyingDetection] = true },
						Extras = {},
						Cooldown = 0.55,
						Damage = 16,
						Range = 16.5
					},
					Title = "Lvl 1. Broke"
				},
				{
					Cost = 3200,
					Image = 3444643559,
					Stats = {
						Attributes = { DoublePistolCrooks = true },
						Extras = { "2 Pistol Crooks spawn at a time." },
						Cooldown = 0.55,
						Damage = 25,
						Detections = { [Enum2.StatusEffect.HiddenDetection] = true },
						Range = 19
					},
					Title = "Lvl. 2 Normie"
				},
				{
					Cost = 16500,
					Image = 3838914605,
					Stats = {
						Attributes = { TommyCrookSpawnTime = 31 },
						Cooldown = 0.18,
						Damage = 25,
						Extras = { "Golden Tommy Crooks (31s Spawn Time)", "5 Damage, 0.18 Firerate, 175 Health" },
						Range = 22
					},
					Title = "Lvl 3. Gamer"
				},
				{
					Cost = 50000,
					Image = 3444644903,
					Stats = {
						Attributes = { TommyDrum = true },
						Cooldown = 0.12,
						Damage = 42,
						Extras = { "Upgraded Gold Tommy Crooks", "6 Damage, 0.12 Firerate, 300 Health" },
						Range = 22
					},
					Title = "Lvl. 4 GOD"
				}
			}
		}
	},
	Properties = {
		DPS_Display = { ["Gun DPS"] = TowerDPS.Default },
		Description = "A mobster that commands henchmen to fight for you.",
		Role = Enum2.TowerRole.Offense,
		Price = {
			Type = Enum2.CurrencyType.Free,
			Eligible = function(instance)
				local level = instance:WaitForChild("Level", 1)
				return level and level.Value >= 30
			end
		},
		Gamepass = { Id = 6757455, Value = 400 },
		Class = Enum2.TowerType.Ground,
		SkinData = {
			Golden = { Icon = 116517852538324, Rarity = Enum2.SkinRarity.Golden },
			Demon = { Icon = 4221838067, Rarity = Enum2.SkinRarity.Event },
			Checker = { Icon = 4343073579, Rarity = Enum2.SkinRarity.Common },
			Spooky = { Icon = 4592599925, Rarity = Enum2.SkinRarity.Event },
			Xmas = { Icon = 4538506451, Rarity = Enum2.SkinRarity.Event },
			Soviet = { Icon = 4592599925, Rarity = Enum2.SkinRarity.Legendary },
			Blue = { Icon = 4592648399, Rarity = Enum2.SkinRarity.Common },
			Red = { Icon = 4592599925, Rarity = Enum2.SkinRarity.Common },
			Cupid = { Icon = 4592599925, Rarity = Enum2.SkinRarity.Legendary },
			Holiday = { Icon = 4343065951, Rarity = Enum2.SkinRarity.Event },
			Pirate = { Icon = 4088821168, Rarity = Enum2.SkinRarity.Rare },
			Necromancer = { Icon = 4088821168, Rarity = Enum2.SkinRarity.Exclusive },
			Corso = { Icon = 4088821168, Rarity = Enum2.SkinRarity.Rare },
			Intern = { Icon = 4088821168, Rarity = Enum2.SkinRarity.Exclusive },
			SteamPunk = { Icon = 4088821168, Rarity = Enum2.SkinRarity.Rare },
			DRKSHDW = { Icon = 4088821168, Rarity = Enum2.SkinRarity.Uncommon },
			Cybernetic = { Icon = 4088821168, Rarity = Enum2.SkinRarity.Rare },
			["Dark Frost"] = { Icon = 125130339305089, Rarity = Enum2.SkinRarity.Rare },
			["Alien Focus"] = { Icon = 133134889361359, Rarity = Enum2.SkinRarity.Rare },
			["Game Master"] = {
				Icon = 75261782948960,
				Rarity = Enum2.SkinRarity.Ultimate,
				Price = {
					Value = 749,
					Type = Enum2.CurrencyType.Robux,
					GiftId = 2828558207,
					Id = 2828558111
				}
			},
			Easter = { Icon = 101408307745429, Rarity = Enum2.SkinRarity.Rare },
			Null = { Icon = 129534020809985, Rarity = Enum2.SkinRarity.Rare },
			Yourself = { Icon = 0, Rarity = Enum2.SkinRarity.Exclusive },
			["Rat King"] = { Icon = 93096777615093, Rarity = Enum2.SkinRarity.Rare },
			Victorian = { Icon = 106585833687838, Rarity = Enum2.SkinRarity.Rare },
			Narrator = {
				Icon = 92111450115834,
				Rarity = Enum2.SkinRarity.Ultimate,
				Price = {
					Value = 1199,
					Type = Enum2.CurrencyType.Robux,
					GiftId = 3555416409,
					Id = 3555415611
				}
			},
			["Pool Day"] = { Icon = 0, Rarity = Enum2.SkinRarity.Uncommon },
			Eclipse = { Icon = 95561649723495, Rarity = Enum2.SkinRarity.Uncommon },
			Vampire = { Icon = 0, Rarity = Enum2.SkinRarity.Uncommon }
		},
		Preview = {
			FieldOfView = 60,
			TowerRotation = CFrame.Angles(0, 2.356194490192345, 0),
			TowerOffset = Vector3.new(0, 0, 0),
			CameraOffset = CFrame.new(0, 0, 6),
			Icon = 6883280552,
			Thumbnail = 0
		},
		Height = 0,
		Category = Enum2.TowerCategory.Intermediate,
		BoundingSize = Vector3.new(0, 0, 0),
		EvolvedTo = "EvolvedKingpin",
		Progression = { MaxLevel = 20, BaseExp = 50, GrowthRate = 1.09 },
		BuyAllLevelsProductId = 3610270179
	}
}