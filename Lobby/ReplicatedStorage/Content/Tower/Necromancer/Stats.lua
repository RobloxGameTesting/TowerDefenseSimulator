local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TowerDPS = require(ReplicatedStorage.Shared.Modules.TowerDPS)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Stats = {
		Default = {
			Defaults = {
				Abilities = {
					{
						Name = "Raise The Dead",
						Description = "Raise the dead to fight for you, summoning skeletons from nearby graves to attack enemies. Skeletons summoned depends on amount of placed graves and grave levels.",
						Price = 0,
						Level = 0,
						Icon = 15229477810,
						Debounce = 5
					}
				},
				Attributes = {
					BuildTime = 1.5,
					BuildDelay = 0.5,
					Buildzone = 7,
					SpawnCount = 3,
					Max_Graves = 3,
					Max_Grave_Level = 1,
					ExplosionDamage = 490,
					ExplosionRadius = 5,
					ExplosionMaxHits = 1000,
					Grave_Cooldown = 2,
					Summon_Debounce = 0.1,
					Summon_Delay = 0.1,
					ProjectileSpeed = 75,
					MaxHits = 1,
					MustAim = true,
					BookAim = 0.4,
					BookDebounce = 0.76,
					SlowTime = 1
				},
				Cooldown = 1,
				Damage = 16,
				MaxAmmo = 176,
				Detections = {
					[Enum2.StatusEffect.FlyingDetection] = false,
					[Enum2.StatusEffect.HiddenDetection] = false,
					[Enum2.StatusEffect.LeadDetection] = true
				},
				Limit = 3,
				Price = 4200,
				Range = 26
			},
			Upgrades = {
				{
					Cost = 3400,
					Image = 15332519996,
					Stats = {
						Damage = 25,
						Cooldown = 1,
						Range = 26,
						MaxAmmo = 225,
						Attributes = {
							ProjectileSpeed = 75,
							MaxHits = 1,
							SpawnCount = 3,
							Max_Graves = 3,
							BuildTime = 1,
							Summon_Delay = 0.1
						},
						Extras = {}
					},
					Tooltips = {
						{
							ButtonText = "Upgraded <font color=\"rgb(255,185,0)\"><b>Necromancy</b></font>",
							Content = {
								{ Text = "Soul Meter: 176 -> 225" },
								{ Text = "Spawns: Sword Skeletons" }
							}
						},
						{
							ButtonText = "Unlock <font color=\"rgb(255,185,0)\"><b>Sword Skeleton</b></font>",
							Header = "Sword Skeleton",
							Content = {
								{ Text = "Health: 125" },
								{ Text = "Damage: 25" },
								{ Text = "Cooldown: 0.7" },
								{ Text = "Range: 6" },
								{ Text = "Speed: 3.3" }
							}
						}
					},
					Title = "Soul Forge"
				},
				{
					Cost = 12000,
					Image = 15332520691,
					Stats = {
						Cooldown = 0.8,
						Damage = 34,
						Range = 28,
						MaxAmmo = 442,
						Detections = { [Enum2.StatusEffect.HiddenDetection] = true },
						Attributes = {
							ProjectileSpeed = 75,
							SpawnCount = 3,
							Max_Graves = 6,
							MaxHits = 1,
							BuildTime = 1,
							Summon_Delay = 0.1
						},
						Extras = {}
					},
					Tooltips = {
						{
							ButtonText = "Upgraded <font color=\"rgb(255,185,0)\"><b>Necromancy</b></font>",
							Content = {
								{ Text = "Soul Meter: 225 -> 442" },
								{ Text = "Max Graves: 3 -> 6" },
								{ Text = "Spawns: Giant Skeletons" }
							}
						},
						{
							ButtonText = "Unlock <font color=\"rgb(255,185,0)\"><b>Giant Skeleton</b></font>",
							Header = "Giant Skeleton",
							Content = {
								{ Text = "Health: 1300" },
								{ Text = "Speed: 3.5" }
							}
						}
					},
					Title = "Skull Centrifuge"
				},
				{
					Cost = 40000,
					Image = 15332520335,
					Stats = {
						Range = 32,
						Damage = 80,
						Cooldown = 0.7,
						MaxAmmo = 1040,
						Attributes = {
							ProjectileSpeed = 60,
							MaxHits = 1,
							Max_Graves = 6,
							Max_Grave_Level = 2,
							BuildTime = 0.8,
							Summon_Delay = 0.1
						},
						Extras = {}
					},
					Tooltips = {
						{
							ButtonText = "Upgraded <font color=\"rgb(255,185,0)\"><b>Necromancy</b></font>",
							Content = {
								{ Text = "Soul Meter: 442 -> 1040" },
								{ Text = "Unlocks lv. 2 Gravestones" },
								{ Text = "Spawns: Skeleton Knights" },
								{ Text = "Spawns: Hallow Guards" }
							}
						},
						{
							ButtonText = "Unlock <font color=\"rgb(255,185,0)\"><b>Skeleton Knight</b></font>",
							Header = "Skeleton Knight",
							Content = {
								{ Text = "Health: 300" },
								{ Text = "Defense: 15%" },
								{ Text = "Damage: 70" },
								{ Text = "Cooldown: 0.7" },
								{ Text = "Range: 6" },
								{ Text = "Speed: 3.3" }
							}
						},
						{
							ButtonText = "Unlock <font color=\"rgb(255,185,0)\"><b>Hallow Guard</b></font>",
							Header = "Hallow Guard",
							Content = {
								{ Text = "Health: 2500" },
								{ Text = "Defense: 15%" },
								{ Text = "Speed: 3.5" }
							}
						}
					},
					Title = "Graveward"
				},
				{
					Cost = 80000,
					Image = 15332519505,
					Stats = {
						Cooldown = 0.4,
						Range = 36,
						Damage = 42,
						MaxAmmo = 2730,
						Detections = { [Enum2.StatusEffect.FlyingDetection] = true },
						Attributes = {
							Max_Graves = 9,
							MaxHits = 3,
							SpawnCount = 3,
							Max_Grave_Level = 3,
							BuildTime = 0.8,
							Summon_Delay = 0.1
						}
					},
					Tooltips = {
						{
							ButtonText = "Upgraded <font color=\"rgb(255,185,0)\"><b>Necromancy</b></font>",
							Content = {
								{
									Text = "Primary attack becomes a laser that can split to attack 3 targets or stack on a single target if not enough targets are in range"
								},
								{
									Text = "Deals split damage based on targets in range. 42 damage for 3 targets, 63 damage for 2 targets, 126 damage for 1 target."
								},
								{ Text = "Max Hits: 1 -> 3" },
								{ Text = "Gravestones Explode (490 DMG)" },
								{ Text = "Soul Meter: 1040 -> 2730" },
								{ Text = "Max Graves: 6 -> 9" },
								{ Text = "Unlocks lv. 3 gravestone" }
							}
						},
						{
							ButtonText = "Unlock <font color=\"rgb(255,185,0)\"><b>Executioner Skeleton</b></font>",
							Header = "Executioner Skeleton",
							Content = {
								{ Text = "Health: 3500" },
								{ Text = "Defense: 25%" },
								{ Text = "Damage: 100" },
								{ Text = "Cooldown: 8" },
								{ Text = "Range: 32" },
								{ Text = "Speed: 1.6" }
							}
						}
					},
					Title = "Apostle of Hades"
				}
			}
		}
	},
	Properties = {
		DPS_Display = { DPS = TowerDPS.Default },
		Description = "Deal damage to collect souls! Collected souls generate gravestones that can be used to resurrect the dead.",
		Role = Enum2.TowerRole.Defense,
		Price = {
			Type = Enum2.CurrencyType.Gems,
			Value = 2250,
			PreviewText = "REACH LEVEL 50 TO UNLOCK TOWER!",
			Eligible = function(instance)
				local level = instance:WaitForChild("Level", 3)
				return level and level.Value >= 50
			end
		},
		Gamepass = { Id = 643819691, Price = 1500 },
		Class = Enum2.TowerType.Ground,
		SkinData = {
			Mage = { Icon = 4863374697, Rarity = Enum2.SkinRarity.Legendary },
			Fallen = { Icon = 18950652558, Rarity = Enum2.SkinRarity.Legendary },
			Duck = { Icon = 106663322139673, Rarity = Enum2.SkinRarity.Legendary },
			["Creepy Santa"] = { Icon = 73735298063200, Rarity = Enum2.SkinRarity.Rare },
			Lunar = { DisplayName = "Moon", Icon = 113180440104773, Rarity = Enum2.SkinRarity.Rare },
			Spooky = { Icon = 0, Rarity = Enum2.SkinRarity.Uncommon }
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
		Level = 0,
		Category = Enum2.TowerCategory.Hardcore,
		BoundingSize = Vector3.new(0, 0, 0)
	}
}