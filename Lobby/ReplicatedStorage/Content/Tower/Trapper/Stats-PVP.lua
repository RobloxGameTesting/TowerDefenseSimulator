local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local TowerDPS = require(ReplicatedStorage.Shared.Modules.TowerDPS)

return {
	Stats = {
		Default = {
			Defaults = {
				Attributes = {
					MaxTraps = 4,
					ThrowTime = 0.5,
					TrapLifespan = 75,
					Traps = {
						Spike = { Damage = 10, Cooldown = 4.5, Range = 1.5, Health = 10 }
					},
					Velocity = 15
				},
				Cooldown = 4.5,
				Damage = 0,
				Price = 500,
				Range = 7,
				Limit = 7
			},
			Upgrades = {
				{
					Cost = 500,
					Image = 16493201931,
					Stats = {
						Attributes = {
							MaxTraps = 5,
							Traps = {
								Spike = { Damage = 20, Cooldown = 4, Range = 1.5, Health = 20 }
							}
						},
						Cooldown = 4
					},
					Tooltips = {
						{
							ButtonText = "Upgraded <font color=\"rgb(255,185,0)\"><b>Max Traps</b></font>",
							Header = "Max Traps Upgrade",
							Content = {
								{ Text = "Max Traps: 5" }
							}
						},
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
					Title = "Faster Throwing"
				},
				{
					Cost = 1500,
					Image = 16493202507,
					Stats = {
						Attributes = {
							MaxTraps = 6,
							Traps = {
								Spike = { Damage = 25, Cooldown = 4, Range = 2, Health = 60 },
								Landmine = {
									Cooldown = 4.5,
									Damage = 45,
									Range = 1,
									ExplosionRadius = 4
								}
							}
						},
						Range = 9
					},
					Tooltips = {
						{
							ButtonText = "Upgraded <font color=\"rgb(255,185,0)\"><b>Max Traps</b></font>",
							Header = "Max Traps Upgrade",
							Content = {
								{ Text = "Max Traps: 6" }
							}
						},
						{
							ButtonText = "Upgrade <font color=\"rgb(255,185,0)\"><b>Spikes</b></font>",
							Header = "Spike Upgrade",
							Content = {
								{ Text = "Spike Cooldown: 4" },
								{ Text = "Spike Health: 60" },
								{ Text = "Spike Damage: 25" }
							}
						},
						{
							ButtonText = "Unlock <font color=\"rgb(255,185,0)\"><b>Mine</b></font>",
							Header = "Unlock Mine",
							Content = {
								{ Text = "Mine Cooldown: 4.5" },
								{ Text = "Mine Damage: 45" },
								{ Text = "Explosion Radius: 4" }
							}
						}
					},
					Title = "Watch your step"
				},
				{
					Cost = 5000,
					Image = 16493202350,
					Stats = {
						Attributes = {
							MaxTraps = 7,
							Traps = {
								Spike = { Damage = 40, Cooldown = 4, Range = 2, Health = 280 },
								Landmine = {
									Cooldown = 3.5,
									Damage = 70,
									Range = 1,
									ExplosionRadius = 4,
									BurnDamage = 5,
									BurnTick = 0.25,
									BurnTime = 2
								}
							}
						},
						Range = 10,
						Cooldown = 4
					},
					Tooltips = {
						{
							ButtonText = "Upgraded <font color=\"rgb(255,185,0)\"><b>Max Traps</b></font>",
							Header = "Max Traps Upgrade",
							Content = {
								{ Text = "Max Traps: 7" }
							}
						},
						{
							ButtonText = "Upgrade <font color=\"rgb(255,185,0)\"><b>Spikes</b></font>",
							Header = "Spike Upgrade",
							Content = {
								{ Text = "Spike Cooldown: 4" },
								{ Text = "Spike Health: 280" },
								{ Text = "Spike Damage: 40" }
							}
						},
						{
							ButtonText = "Upgrade <font color=\"rgb(255,185,0)\"><b>Mine</b></font>",
							Header = "Mine Upgrade",
							Content = {
								{ Text = "Mine Cooldown: 3.5" },
								{ Text = "Mine Damage: 70" },
								{ Text = "Explosion Radius: 4" },
								{ Text = "Causes burn damage" }
							}
						}
					},
					Title = "Better Traps"
				},
				{
					Cost = 13500,
					Image = 16493202129,
					Stats = {
						Attributes = {
							MaxTraps = 9,
							Traps = {
								Spike = { Damage = 60, Cooldown = 4, Range = 2, Health = 600 },
								Landmine = {
									Cooldown = 2.25,
									Damage = 130,
									Range = 1,
									ExplosionRadius = 5,
									DefenseMelt = 0,
									BurnDamage = 7,
									BurnTick = 0.25,
									BurnTime = 5
								},
								BearTrap = {
									Damage = 350,
									Cooldown = 2.75,
									Range = 1,
									StunLength = 3
								}
							}
						},
						Cooldown = 2,
						Range = 10
					},
					Tooltips = {
						{
							ButtonText = "Upgraded <font color=\"rgb(255,185,0)\"><b>Max Traps</b></font>",
							Header = "Max Traps Upgrade",
							Content = {
								{ Text = "Max Traps: 9" }
							}
						},
						{
							ButtonText = "Upgrade <font color=\"rgb(255,185,0)\"><b>Spikes</b></font>",
							Header = "Spike Upgrade",
							Content = {
								{ Text = "Spike Cooldown: 4" },
								{ Text = "Spike Health: 600" },
								{ Text = "Spike Damage: 60" }
							}
						},
						{
							ButtonText = "Upgrade <font color=\"rgb(255,185,0)\"><b>Mines</b></font>",
							Header = "Mine Upgrade",
							Content = {
								{ Text = "Mine Cooldown: 2.25" },
								{ Text = "Mine Damage: 130" },
								{ Text = "Explosion Radius: 5" },
								{ Text = "Burn Time: 5 Seconds" },
								{ Text = "Burn Tick: 0.25" },
								{ Text = "Burn Damage: 7" }
							}
						},
						{
							ButtonText = "Unlock <font color=\"rgb(255,185,0)\"><b>Bear Trap</b></font>",
							Header = "Unlock Bear Trap",
							Content = {
								{ Text = "Bear Trap Cooldown: 2.75" },
								{ Text = "Bear Trap Damage: 350" },
								{ Text = "Stun Time: 4" }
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
			Hermit = { Icon = 130310121167383, Rarity = Enum2.SkinRarity.Rare }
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