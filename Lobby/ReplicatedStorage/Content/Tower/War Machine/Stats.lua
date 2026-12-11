local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local TowerDPS = require(ReplicatedStorage.Shared.Modules.TowerDPS)

local Stats = {
	Stats = {
		Default = {
			Defaults = {
				Abilities = {
					{
						Name = "Convoy",
						DisplayName = "Convoy",
						Description = "Deploys a convoy of railgun tanks that will fire at enemies in range.",
						Level = 4,
						Icon = 3444568580,
						Debounce = 60,
						Price = 3500
					}
				},
				Detections = {
					[Enum2.StatusEffect.FlyingDetection] = false,
					[Enum2.StatusEffect.HiddenDetection] = false
				},
				Attributes = {
					RevTime = 3,
					MinUpgradeForMinigunRevSpool = 3,
					AnimatedFireLoopPeriod = 0.265,
					VisualOverrides = {
						MeshTextureFrom = { "rbxassetid://4986831402", "http://www.roblox.com/asset/?id=4986831402" },
						MeshTextureTo = "rbxassetid://4987137990",
						BarrelNeonColor = Color3.fromRGB(110, 153, 202)
					},
					SlowTime = 2,
					MissileUnlockLevel = 2,
					MissileTime = 2,
					RocketBurstGap = 0.16,
					RocketVolleyCount = 1,
					RocketSpeed = 28,
					RocketArcGravity = 2.4,
					ExplosionRadius = 4.5,
					ExplosionDamage = 40,
					Spread = 10,
					RangeBuff = 0,
					CooldownBuff = 0,
					DamageBuff = 0,
					MissileTracerColor = Color3.fromRGB(152, 238, 234),
					MissileImpactMaterial = Enum.Material.Neon,
					MissileAsset = "FastRocket",
					TankSpawnCount = 0,
					TankSpawnGap = 2.5
				},
				Limit = 5,
				Price = 6750,
				Range = 13,
				Cooldown = 0.175,
				Damage = 10
			},
			Upgrades = {
				[0] = { Title = "War Machine", Cost = 0, Stats = {} },
				{
					Title = "Improved Handling",
					Cost = 1500,
					Image = 4989372339,
					Stats = { Range = 18, Cooldown = 0.15 }
				},
				{
					Title = "Stark Missile",
					Cost = 5000,
					Image = 4989372568,
					Stats = {
						Range = 18,
						Damage = 12,
						Cooldown = 0.15,
						Attributes = { RangeBuff = 10 }
					},
					Tooltips = {
						{
							ButtonText = "Unlock Command Aura",
							Header = "Ally Boost",
							Content = {
								{ Text = "Towers in radius gain +10% range" }
							}
						},
						{
							ButtonText = "Unlock Stark Missiles",
							Header = "Periodically fires rockets at enemies",
							Content = {
								{ Text = "Rocket Volley Count: 1" },
								{ Text = "Rocket Damage: 40" },
								{ Text = "Rocket Cooldown: 2s" },
								{ Text = "Explosion Radius: 4.5" }
							}
						}
					}
				},
				{
					Title = "Epic Armor Plating",
					Cost = 20000,
					Image = 3584258139,
					Stats = {
						Attributes = { CooldownBuff = 10, RocketVolleyCount = 2 },
						Damage = 20,
						Cooldown = 0.09
					},
					Tooltips = {
						{
							ButtonText = "Upgraded Command Aura",
							Header = "Ally Boost",
							Content = {
								{ Text = "Towers in radius gain a +10% cooldown reduction" }
							}
						},
						{
							ButtonText = "Upgraded Stark Missiles",
							Header = "Periodically fires rockets at enemies",
							Content = {
								{ Text = "Rocket Volley Count: 1 > 2" }
							}
						},
						{
							ButtonText = "Dual Miniguns",
							Header = "Needs time to rev up before reigning fire",
							Content = {
								{ Text = "Rev Up Time: 3s" }
							}
						}
					}
				},
				{
					Title = "Ultra Charged Body Armor",
					Cost = 50000,
					Image = 4989373124,
					Stats = {
						Attributes = {
							ExplosionRadius = 6,
							ExplosionDamage = 60,
							DamageBuff = 10,
							RocketVolleyCount = 3,
							TankSpawnCount = 2
						},
						Detections = { [Enum2.StatusEffect.HiddenDetection] = true },
						Range = 24,
						Damage = 45,
						Cooldown = 0.09
					},
					Tooltips = {
						{
							ButtonText = "Unlock Convoy",
							Header = "Convoy",
							Content = {
								{ Text = "Deploy 2 Railgun Tanks in a sequence on use." }
							}
						},
						{
							ButtonText = "Upgraded Command Aura",
							Header = "Ally Boost",
							Content = {
								{ Text = "Towers in radius gain a +10% damage buff" }
							}
						},
						{
							ButtonText = "Upgraded Stark Missiles",
							Header = "Periodically fires rockets at enemies",
							Content = {
								{ Text = "Rocket Volley Count: 2 > 3" },
								{ Text = "Rocket Damage: 40 > 60" },
								{ Text = "Explosion Radius: 4.5 > 6" }
							}
						}
					}
				},
				{
					Title = "To the Void and Back",
					Cost = 125000,
					Image = 4989373460,
					AbilityUpgrades = {
						{
							Name = "Convoy",
							Stats = { Price = 3500 }
						}
					},
					Stats = {
						Attributes = {
							ExplosionRadius = 7,
							ExplosionDamage = 75,
							MissileTime = 1.75,
							RangeBuff = 15,
							CooldownBuff = 15,
							DamageBuff = 15,
							RocketVolleyCount = 4,
							TankSpawnCount = 3,
							RevTime = 2.5
						},
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = true,
							FreezeImmune = true
						},
						Range = 26,
						Damage = 70,
						Cooldown = 0.09
					},
					Tooltips = {
						{
							ButtonText = "Finalized Command Aura",
							Header = "Trinity Boosts",
							Content = {
								{ Text = "...and so he left, with everything but his humanity.." },
								{ Text = "All buffs increase to +15%." }
							}
						},
						{
							ButtonText = "Upgraded Convoy",
							Header = "Convoy",
							Content = {
								{ Text = "Deploy 4 Railgun Tanks in a sequence on use." }
							}
						},
						{
							ButtonText = "Upgraded Stark Missiles",
							Header = "Periodically fires rockets at enemies",
							Content = {
								{ Text = "Rocket Volley Count: 3 > 4" },
								{ Text = "Rocket Damage: 60 > 75" },
								{ Text = "Rocket Cooldown: 2s > 1.75s" }
							}
						},
						{
							ButtonText = "Upgraded Dual Miniguns",
							Header = "Needs time to rev up before reigning fire",
							Content = {
								{ Text = "Rev Up Time: 3s > 2.5s" }
							}
						}
					}
				}
			}
		}
	},
	Properties = {
		DPS_Display = { Default = TowerDPS.Default },
		Description = "The last recourse of the Threat Defense Strategy. Dual miniguns, rapid burst rockets, multiple passive support boosts and railgun tank convoys; nothing will stand in his way.",
		Role = Enum2.TowerRole.Offense,
		Class = Enum2.TowerType.Ground,
		Preview = {
			FieldOfView = 60,
			TowerRotation = CFrame.Angles(0, 3.9269908169872414, 0),
			TowerOffset = Vector3.new(0, 0, 0),
			CameraOffset = CFrame.new(0, 0, 6),
			Icon = 6883317252,
			Thumbnail = 0
		},
		Height = 0,
		Price = { Type = Enum2.CurrencyType.Gems, Value = 999999999999999 },
		Category = Enum2.TowerCategory.Exclusive,
		BoundingSize = Vector3.new(0, 0, 0),
		DisplayName = "War Machine"
	}
}

Stats.Defaults = Stats.Stats.Default.Defaults

return Stats