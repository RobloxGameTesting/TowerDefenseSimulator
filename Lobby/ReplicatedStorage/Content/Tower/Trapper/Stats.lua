local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local TowerDPS = require(ReplicatedStorage.Shared.Modules.TowerDPS)

return {
	Stats = {
		Default = {
			Defaults = {
				Attributes = {
					MaxTraps = 6,
					ThrowTime = 0.5,
					TrapLifespan = 25,
					Traps = {
						Spike = { Damage = 10, Cooldown = 4, Range = 1.5, Health = 10 }
					},
					Velocity = 15
				},
				Damage = 0,
				Price = 500,
				Cooldown = 4,
				Range = 7,
				Limit = 7,
				Detections = { [Enum2.StatusEffect.HiddenDetection] = true }
			},
			Upgrades = {
				{
					Cost = 500,
					Image = 16493201931,
					Stats = {
						Attributes = {
							MaxTraps = 6,
							Traps = {
								Spike = { Damage = 20, Cooldown = 4, Range = 1.5, Health = 20 }
							}
						},
						Cooldown = 4
					},
					Tooltips = {
						{
							ButtonText = "Upgrade <font color=\"rgb(255,185,0)\"><b>Spikes</b></font>",
							Header = "Spike Upgrade",
							Content = {
								{ Text = "Spike Cooldown: 4" },
								{ Text = "Spike Health: 20" },
								{ Text = "Spike Damage: 20" }
							}
						}
					},
					Title = "Sharper Spikes"
				},
				{
					Cost = 1500,
					Image = 16493202507,
					Stats = {
						Attributes = {
							MaxTraps = 7,
							Traps = {
								Spike = { Damage = 25, Cooldown = 4, Range = 2, Health = 75 },
								Landmine = {
									Cooldown = 4,
									Damage = 50,
									Range = 1,
									ExplosionRadius = 5,
									BurnDamage = 5,
									BurnTick = 0.25,
									BurnTime = 1
								}
							}
						},
						Range = 9,
						Cooldown = 4
					},
					Tooltips = {
						{
							ButtonText = "Upgrade <font color=\"rgb(255,185,0)\"><b>Trap Limit</b></font>",
							Header = "Trap Limit Upgrade",
							Content = {
								{ Text = "Max Traps: 7" }
							}
						},
						{
							ButtonText = "Upgrade <font color=\"rgb(255,185,0)\"><b>Spikes</b></font>",
							Header = "Spike Upgrade",
							Content = {
								{ Text = "Spike Cooldown: 4" },
								{ Text = "Spike Health: 75" },
								{ Text = "Spike Damage: 25" }
							}
						},
						{
							ButtonText = "Unlock <font color=\"rgb(255,185,0)\"><b>Mine</b></font>",
							Header = "Unlock Mine",
							Content = {
								{ Text = "Mine Cooldown: 4" },
								{ Text = "Mine Damage: 50" },
								{ Text = "Explosion Radius: 5" },
								{ Text = "Burn Damage: 5" },
								{ Text = "Burn Tick Rate: 0.25s" },
								{ Text = "Burn Time: 1s" }
							}
						}
					},
					Title = "Watch your step"
				},
				{
					Cost = 6000,
					Image = 16493202350,
					Stats = {
						Attributes = {
							MaxTraps = 9,
							Traps = {
								Spike = { Damage = 45, Cooldown = 3, Range = 2, Health = 225 },
								Landmine = {
									Cooldown = 3,
									Damage = 100,
									Range = 1,
									ExplosionRadius = 5,
									BurnDamage = 3,
									BurnTick = 0.25,
									BurnTime = 2
								}
							}
						},
						Range = 10,
						Cooldown = 3
					},
					Tooltips = {
						{
							ButtonText = "Upgrade <font color=\"rgb(255,185,0)\"><b>Trap Limit</b></font>",
							Header = "Trap Limit Upgrade",
							Content = {
								{ Text = "Max Traps: 8" }
							}
						},
						{
							ButtonText = "Upgrade <font color=\"rgb(255,185,0)\"><b>Spikes</b></font>",
							Header = "Spike Upgrade",
							Content = {
								{ Text = "Spike Cooldown: 3" },
								{ Text = "Spike Health: 225" },
								{ Text = "Spike Damage: 45" }
							}
						},
						{
							ButtonText = "Upgrade <font color=\"rgb(255,185,0)\"><b>Mine</b></font>",
							Header = "Mine Upgrade",
							Content = {
								{ Text = "Mine Cooldown: 3" },
								{ Text = "Mine Damage: 100" },
								{ Text = "Explosion Radius: 5" },
								{ Text = "Burn Damage: 3" },
								{ Text = "Burn Tick Rate: 0.25s" },
								{ Text = "Burn Time: 2s" }
							}
						}
					},
					Title = "Better Traps"
				},
				{
					Cost = 11500,
					Image = 16493202129,
					Stats = {
						Attributes = {
							MaxTraps = 13,
							Traps = {
								Spike = { Damage = 65, Cooldown = 2.5, Range = 2, Health = 325 },
								Landmine = {
									Cooldown = 2.5,
									Damage = 160,
									Range = 1,
									ExplosionRadius = 6,
									DefenseMelt = 0,
									BurnDamage = 4,
									BurnTick = 0.25,
									BurnTime = 5
								},
								BearTrap = {
									Damage = 325,
									Cooldown = 2.5,
									Range = 1,
									StunLength = 3
								}
							}
						},
						Range = 10,
						Cooldown = 2.5
					},
					Tooltips = {
						{
							ButtonText = "Upgrade <font color=\"rgb(255,185,0)\"><b>Trap Limit</b></font>",
							Header = "Trap Limit Upgrade",
							Content = {
								{ Text = "Max Traps: 14" }
							}
						},
						{
							ButtonText = "Upgrade <font color=\"rgb(255,185,0)\"><b>Spikes</b></font>",
							Header = "Spike Upgrade",
							Content = {
								{ Text = "Spike Cooldown: 2.5" },
								{ Text = "Spike Health: 350" },
								{ Text = "Spike Damage: 70" }
							}
						},
						{
							ButtonText = "Upgrade <font color=\"rgb(255,185,0)\"><b>Mines</b></font>",
							Header = "Mine Upgrade",
							Content = {
								{ Text = "Mine Cooldown: 2.5" },
								{ Text = "Mine Damage: 175" },
								{ Text = "Explosion Radius: 6" },
								{ Text = "Burn Time: 5s" },
								{ Text = "Burn Tick Rate: 0.25s" },
								{ Text = "Burn Damage: 10" }
							}
						},
						{
							ButtonText = "Unlock <font color=\"rgb(255,185,0)\"><b>Bear Trap</b></font>",
							Header = "Unlock Bear Trap",
							Content = {
								{ Text = "Bear Trap Cooldown: 2.5" },
								{ Text = "Bear Trap Damage: 325" },
								{ Text = "Stun Time: 3s" }
							}
						}
					},
					Title = "Don't try this at home"
				}
			}
		}
	},
	Properties = {
		DPS_Display = {
			Default = TowerDPS.SelectedTrap,
			["Burn DPS"] = {
				Calculate = TowerDPS.TrapBurn("Landmine"),
				Option = { Name = "Trap", Value = "Landmine" }
			},
			["Total DPS"] = {
				Calculate = TowerDPS.TrapDamageOverTime("Landmine"),
				Option = { Name = "Trap", Value = "Landmine" }
			}
		},
		Description = "Watch your step.. Place various traps on the path to damage and stun enemies!",
		Role = Enum2.TowerRole.Defense,
		Price = { Type = Enum2.CurrencyType.Coins, Value = 3000 },
		Class = Enum2.TowerType.Ground,
		SkinData = {
			Plushie = { Icon = 4690285744, Rarity = Enum2.SkinRarity.Exclusive },
			["Dark Frost"] = { Icon = 120378214035608, Rarity = Enum2.SkinRarity.Rare },
			["Mallard Duck"] = { Icon = 128010558189605, Rarity = Enum2.SkinRarity.Rare },
			Hermit = { Icon = 130310121167383, Rarity = Enum2.SkinRarity.Rare },
			Banned = { Icon = 130310121167383, Rarity = Enum2.SkinRarity.Exclusive },
			["Jolly Tree"] = { Icon = 72043309574728, Rarity = Enum2.SkinRarity.Common },
			Holiday = { Icon = 80676421892989, Rarity = Enum2.SkinRarity.Uncommon },
			Chocolatier = { Icon = 97990283366444, Rarity = Enum2.SkinRarity.Common },
			Void = { Icon = 4088821168, Rarity = Enum2.SkinRarity.Uncommon },
			Crew = { Icon = 129651968567178, Rarity = Enum2.SkinRarity.Exclusive },
			["Coconut Lover"] = { Icon = 130310121167383, Rarity = Enum2.SkinRarity.Uncommon },
			Clown = { Icon = 108000901102533, Rarity = Enum2.SkinRarity.Uncommon }
		},
		Preview = {
			FieldOfView = 60,
			TowerRotation = CFrame.Angles(0, 3.9269908169872414, 0),
			TowerOffset = Vector3.new(0, 0, 0),
			CameraOffset = CFrame.new(0, 0, 6),
			Icon = 6883281690,
			Thumbnail = 0
		},
		Height = 0,
		Category = Enum2.TowerCategory.Intermediate,
		BoundingSize = Vector3.new(0, 0, 0)
	}
}