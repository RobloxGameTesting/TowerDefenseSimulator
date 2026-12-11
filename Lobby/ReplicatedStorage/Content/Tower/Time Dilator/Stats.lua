local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Stats = {
		Default = {
			Defaults = {
				Limit = 2,
				Price = 4500,
				Damage = 0,
				Cooldown = 0,
				Range = 26,
				HideTargetingMode = true,
				Attributes = {
					SlowScale = 0.9,
					FastScale = 1.1,
					AffectsAbilities = false,
					AffectsConsumables = false,
					FieldHeight = 30,
					AffectsUnitCooldowns = false,
					ShieldRechargeTime = 6
				},
				Abilities = {
					{
						Name = "Time Warp",
						Description = "Switch the field between Slow and Fast time.",
						Price = 0,
						Level = 0,
						Icon = 104306740967063,
						IconByState = {
							State = "TimeMode",
							Icons = { Slow = 104306740967063, Fast = 112531276646409 }
						},
						Debounce = 50
					}
				}
			},
			Upgrades = {
				{
					Title = "Active Time Battle",
					Image = 125613868255564,
					Cost = 4000,
					Stats = {
						Damage = 0,
						Cooldown = 0,
						Range = 26,
						Attributes = {
							SlowScale = 0.9,
							FastScale = 1.15,
							AffectsAbilities = false,
							AffectsConsumables = true,
							FieldHeight = 30,
							AffectsUnitCooldowns = false,
							ShieldRechargeTime = 6
						}
					},
					Tooltips = {
						{
							ButtonText = "Upgraded <font color=\"rgb(255,185,0)\"><b>Time Field</b></font>",
							Content = {
								{ Text = "Fast Scale: 1.1 > 1.15" },
								{
									Text = "Consumable Cooldown rates are now affected by time dilation"
								}
							}
						}
					}
				},
				{
					Title = "Paradox Limiters",
					Image = 89892095792760,
					Cost = 6000,
					Stats = {
						Damage = 0,
						Cooldown = 0,
						Range = 26,
						Attributes = {
							SlowScale = 0.9,
							FastScale = 1.15,
							AffectsAbilities = false,
							AffectsConsumables = true,
							FieldHeight = 30,
							AffectsUnitCooldowns = true,
							ShieldRechargeTime = 6
						}
					},
					Tooltips = {
						{
							ButtonText = "Upgraded <font color=\"rgb(255,185,0)\"><b>Time Field</b></font>",
							Content = {
								{ Text = "Unit spawn cooldowns are now affected by time dilation" }
							}
						}
					}
				},
				{
					Title = "Hourglass Stabilizers",
					Image = 103148587800061,
					Cost = 13000,
					Stats = {
						Damage = 0,
						Cooldown = 0,
						Range = 26,
						Attributes = {
							SlowScale = 0.85,
							FastScale = 1.2,
							AffectsAbilities = false,
							AffectsConsumables = true,
							FieldHeight = 30,
							AffectsUnitCooldowns = true,
							ShieldRechargeTime = 6
						}
					},
					Tooltips = {
						{
							ButtonText = "Upgraded <font color=\"rgb(255,185,0)\"><b>Time Field</b></font>",
							Content = {
								{ Text = "Fast Scale: 1.15 > 1.2" },
								{ Text = "Slow Scale: 0.9 > 0.85" }
							}
						}
					}
				},
				{
					Title = "Warp Drive",
					Image = 102745980807224,
					Cost = 17000,
					Stats = {
						Damage = 0,
						Cooldown = 0,
						Range = 26,
						Attributes = {
							SlowScale = 0.8,
							FastScale = 1.2,
							AffectsAbilities = true,
							AffectsConsumables = true,
							FieldHeight = 30,
							AffectsUnitCooldowns = true,
							ShieldRechargeTime = 6
						},
						Abilities = {
							{
								Name = "Time Warp",
								Description = "Switch the field between Slow and Fast time.",
								Price = 0,
								Level = 0,
								Icon = 104306740967063,
								IconByState = {
									State = "TimeMode",
									Icons = { Slow = 104306740967063, Fast = 112531276646409 }
								},
								Debounce = 25
							}
						}
					},
					Tooltips = {
						{
							ButtonText = "Upgraded <font color=\"rgb(255,185,0)\"><b>Time Warp</b></font>",
							Content = {
								{ Text = "Time Warp Cooldown: 50s > 25s" },
								{ Text = "Slow Scale: 0.85 > 0.8" },
								{ Text = "Ability cooldowns are now affected by time dilation" }
							}
						}
					}
				},
				{
					Title = "B.U.N.N.Y",
					Image = 102788349606687,
					Cost = 25000,
					Stats = {
						Damage = 0,
						Cooldown = 0,
						Range = 26,
						Attributes = {
							SlowScale = 0.75,
							FastScale = 1.3,
							AffectsAbilities = true,
							AffectsConsumables = true,
							FieldHeight = 30,
							AffectsUnitCooldowns = true,
							ShieldRechargeTime = 3
						},
						Abilities = {
							{
								Name = "Time Warp",
								Description = "Switch the field between Slow and Fast time.",
								Price = 0,
								Level = 0,
								Icon = 104306740967063,
								IconByState = {
									State = "TimeMode",
									Icons = { Slow = 104306740967063, Fast = 112531276646409 }
								},
								Debounce = 25
							}
						}
					},
					Tooltips = {
						{
							ButtonText = "Upgraded <font color=\"rgb(255,185,0)\"><b>Time Field</b></font>",
							Content = {
								{ Text = "Slow Scale: 0.8 > 0.75" },
								{ Text = "Fast Scale: 1.2 > 1.3" },
								{ Text = "Shield Recharge Time: 6s > 3s" }
							}
						}
					}
				}
			}
		}
	},
	Properties = {
		Gamepass = { Id = 2066732231, GiftId = 3728275392 },
		Price = {
			Type = Enum2.CurrencyType.Gems,
			Value = 3000,
			PreviewText = "REACH LEVEL 50 TO UNLOCK TOWER!",
			Eligible = function(instance)
				local level = instance:WaitForChild("Level", 1)
				return level and level.Value >= 50
			end
		},
		Description = "Nerd Duck's newest technological marvel, the Time Dilator! Manipulate time scale of everything in range, fast or slow.",
		Role = Enum2.TowerRole.Support,
		Class = Enum2.TowerType.Ground,
		SkinData = {},
		Preview = {
			FieldOfView = 60,
			TowerRotation = CFrame.Angles(0, 3.9269908169872414, 0),
			TowerOffset = Vector3.new(0, -0.5, -1.5),
			CameraOffset = CFrame.new(0, 0, 6),
			Icon = 0,
			Thumbnail = 0
		},
		Height = 0,
		Level = 50,
		Category = Enum2.TowerCategory.Hardcore,
		BoundarySize = 2.25,
		BoundingSize = Vector3.new(0, 0, 0),
		RangeBoostImmune = true
	}
}