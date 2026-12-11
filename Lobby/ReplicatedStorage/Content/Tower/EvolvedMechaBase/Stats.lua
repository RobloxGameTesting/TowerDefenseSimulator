local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Modules = ReplicatedStorage.Shared.Modules

local Enum2 = require(Modules.Enum)
local DPSBuilder = require(script.Parent.DPSBuilder)
local TooltipBuilder = require(script.Parent.TooltipBuilder)

local attributes = {}

attributes.UnitQueues = {
	{ UnitName = "EvolvedMech1", SpawnTime = 55, Upgrade = 0 }
}
attributes.ShockBarrierLifetime = 20
attributes.ShockBarrierDamage = 50
attributes.ShockBarrierStunTime = 0.25
attributes.ShockBarrierRange = 3
attributes.ShockBarrierBoundary = 2
attributes.ShockBarrierDetections = {
	[Enum2.StatusEffect.HiddenDetection] = true,
	[Enum2.StatusEffect.FlyingDetection] = false
}
attributes.BOF_Duration = 60
attributes.BOF_Height = 50
attributes.BOF_ArrivalDelay = 4
attributes.BOF_ArrivalDuration = 0.5
attributes.BOF_OrbitDuration = 120
local set = {
	[Enum2.StatusEffect.HiddenDetection] = true,
	[Enum2.StatusEffect.FlyingDetection] = true
}
attributes.BOF_Detections = set

attributes.BOF_GatlingCount = 5
attributes.BOF_GatlingDamage = 12
attributes.BOF_GatlingCooldown = 0.1
attributes.BOF_MissileCount = 20
attributes.BOF_MissileDamage = 80
attributes.BOF_MissileCooldown = 6
attributes.BOF_MissileBurstCooldown = 0.1
attributes.BOF_MissileRadius = 4
attributes.BOF_ExplosionDamageFalloff = false
attributes.BOF_MissileSpeed = 50
attributes.BOF_MissileAccuracy = NumberRange.new(0, 10)
attributes.BOF_LaserDamage = 500
attributes.BOF_LaserDamageFalloff = true
attributes.BOF_LaserDamageFalloffSettings = {
	{ RadiusPercent = 20, DamagePercent = 100 },
	{ RadiusPercent = 55, DamagePercent = 40 },
	{ RadiusPercent = 100, DamagePercent = 10 }
}

attributes.BOF_LaserTickRate = 0.1
attributes.BOF_LaserCooldown = 20
attributes.BOF_LaserRadius = 6
attributes.BOF_LaserDuration = 3.5
attributes.BOF_LaserChargeDuration = 2
attributes.BOF_LaserTravelTime = 0.15
attributes.BOF_LaserMoveSpeed = 20
return {
	Stats = {
		Default = {
			Defaults = {
				Price = 12000,
				Damage = 0,
				Cooldown = 0,
				Range = 0,
				Limit = 3,
				Attributes = attributes,
				Detections = { FreezeImmune = true, StunImmune = true },
				Abilities = {
					{
						Name = "Shock Barrier",
						Description = "Place a barrier that damages and stuns enemies on the track.",
						Icon = 106812032522550,
						Level = 3,
						Price = 0,
						Debounce = 60
					},
					{
						Name = "Emergency Order",
						Description = "Place a Commander Mech on the track, dealing impact damage when it lands.",
						Icon = 137509291717115,
						Level = 6,
						Path = 2,
						Price = 5000,
						InitialCooldown = 45,
						Debounce = 90
					},
					{
						Name = "Bliss of Finality",
						Description = "Summon Support from another universe to obliterate the battlefield",
						Icon = 104653793065010,
						Level = 6,
						Path = 1,
						Price = 60000,
						InitialCooldown = 120,
						Debounce = 180
					}
				}
			},
			Upgrades = {
				{
					Title = "Bunker Down",
					Cost = 1526,
					Image = 81850022566158,
					Stats = {
						Attributes = {
							UnitQueues = {
								{ UnitName = "EvolvedMech1", SpawnTime = 45, Upgrade = 0 }
							}
						}
					},
					Tooltips = { TooltipBuilder.summonMech({
							Name = "Mark I",
							Icon = 76068595420643,
							SpawnTime = 45,
							Health = 2000,
							Range = 22,
							BulletDamage = 6,
							BulletCooldown = 0.19
						}, true) }
				},
				{
					Title = "New Hardware",
					Cost = 8077,
					Image = 115234511830033,
					Stats = {
						Attributes = {
							UnitQueues = {
								{ UnitName = "EvolvedMech2", SpawnTime = 45, Upgrade = 0 }
							}
						}
					},
					Tooltips = { TooltipBuilder.summonMech({
							Name = "Mark II",
							Icon = 77426732596418,
							SpawnTime = 45,
							Health = 3500,
							Range = 22,
							BulletDamage = 9,
							BulletCooldown = 0.19
						}, true) }
				},
				{
					Title = "Stormbreaker Grid",
					Cost = 12000,
					Image = 70879603673150,
					Stats = {
						Attributes = {
							UnitQueues = {
								{ UnitName = "EvolvedMech2", SpawnTime = 45, Upgrade = 0 },
								{ UnitName = "EvolvedMech1", SpawnTime = 40, Upgrade = 0 }
							}
						}
					},
					Tooltips = {
						TooltipBuilder.shockBarrier({
							Damage = 50,
							StunDuration = 0.25,
							Lifetime = 20,
							Radius = 3,
							Cooldown = 60
						}),
						TooltipBuilder.summonMech({
							Name = "Mark II",
							Icon = 77426732596418,
							SpawnTime = 45,
							Health = 3500,
							Range = 22,
							BulletDamage = 9,
							BulletCooldown = 0.19
						}, true),
						TooltipBuilder.summonMech({
							Name = "Mark I",
							Icon = 76068595420643,
							SpawnTime = 40,
							Health = 2000,
							Range = 22,
							BulletDamage = 6,
							BulletCooldown = 0.19
						}, true)
					}
				},
				{
					{
						Title = "Mass Production",
						Cost = 15000,
						Image = 87566511741776,
						Stats = {
							Attributes = {
								UnitQueues = {
									{ UnitName = "EvolvedMech2", SpawnTime = 40, Upgrade = 1 },
									{ UnitName = "EvolvedMech2", SpawnTime = 35, Upgrade = 0 }
								},
								ShockBarrierLifetime = 30,
								ShockBarrierDamage = 50,
								ShockBarrierStunTime = 0.5
							},
							Abilities = {
								{
									Name = "Shock Barrier",
									Description = "Place a barrier that damages and stuns enemies on the track.",
									Level = 3,
									Price = 0,
									Debounce = 60
								}
							}
						},
						Tooltips = {
							TooltipBuilder.summonMech({
								Name = "F.M.B. Mark II",
								Icon = 77426732596418,
								SpawnTime = 40,
								Health = 5000,
								Range = 22,
								BulletDamage = 9,
								BulletCooldown = 0.19,
								MissileDamage = 20,
								MissileCount = 2,
								MissileCooldown = 3,
								MissileRadius = 2
							}, true),
							TooltipBuilder.summonMech({
								Name = "Mark II",
								Icon = 77426732596418,
								SpawnTime = 35,
								Health = 3500,
								Range = 22,
								BulletDamage = 9,
								BulletCooldown = 0.19
							}, true)
						}
					},
					{
						Title = "Improved Facilities",
						Cost = 28750,
						Image = 113909158042573,
						Stats = {
							Attributes = {
								UnitQueues = {
									{ UnitName = "EvolvedMech3", SpawnTime = 40, Upgrade = 0 },
									{ UnitName = "EvolvedMech3", SpawnTime = 40, Upgrade = 0 }
								},
								ShockBarrierLifetime = 10,
								ShockBarrierDamage = 100,
								ShockBarrierStunTime = 0.1
							},
							Abilities = {
								{
									Name = "Shock Barrier",
									Description = "Place a barrier that damages and stuns enemies on the track.",
									Level = 3,
									Price = 0,
									Debounce = 30
								}
							}
						},
						Tooltips = { TooltipBuilder.summonMech({
								Name = "Assault Mark III",
								Icon = 94233351519131,
								SpawnTime = 40,
								Count = 2,
								Health = 2000,
								Range = 30,
								BulletDamage = 15,
								BulletCooldown = 0.12,
								MissileDamage = 50,
								MissileCount = 2,
								MissileCooldown = 3,
								MissileRadius = 2
							}, true) }
					}
				},
				{
					{
						Title = "Experimental R&D",
						Cost = 21500,
						Image = 92441927834632,
						Stats = {
							Attributes = {
								UnitQueues = {
									{
										UnitName = "EvolvedMech3",
										SpawnTime = 40,
										Upgrade = 1,
										UpgradePath = 1
									},
									{ UnitName = "EvolvedMech2", SpawnTime = 35, Upgrade = 1 }
								},
								ShockBarrierLifetime = 45,
								ShockBarrierDamage = 50,
								ShockBarrierStunTime = 0.75
							}
						},
						Tooltips = {
							TooltipBuilder.summonMech({
								Name = "Mark III",
								Icon = 94233351519131,
								SpawnTime = 40,
								Health = 7000,
								Range = 25,
								BulletDamage = 14,
								BulletCooldown = 0.17,
								MissileDamage = 60,
								MissileCount = 2,
								MissileCooldown = 3,
								MissileRadius = 2
							}, true),
							TooltipBuilder.summonMech({
								Name = "F.M.B. Mark II",
								Icon = 77426732596418,
								SpawnTime = 35,
								Health = 5000,
								Range = 22,
								BulletDamage = 9,
								BulletCooldown = 0.19,
								MissileDamage = 20,
								MissileCount = 2,
								MissileCooldown = 3,
								MissileRadius = 2
							}, true)
						}
					},
					{
						Title = "Streamlined Factories",
						Cost = 37500,
						Image = 97483329929562,
						Stats = {
							Attributes = {
								UnitQueues = {
									{
										UnitName = "EvolvedMech3",
										SpawnTime = 40,
										Upgrade = 1,
										UpgradePath = 2
									},
									{ UnitName = "EvolvedMech3", SpawnTime = 40, Upgrade = 0 }
								},
								ShockBarrierLifetime = 15,
								ShockBarrierDamage = 250,
								ShockBarrierStunTime = 0.1
							}
						},
						Tooltips = {
							TooltipBuilder.summonMech({
								Name = "Dawnmaker Mark III",
								Icon = 94233351519131,
								SpawnTime = 40,
								Health = 2500,
								Range = 35,
								BulletDamage = 15,
								BulletCooldown = 0.15,
								MissileDamage = 160,
								MissileCount = 4,
								MissileCooldown = 2,
								MissileRadius = 2
							}, true),
							TooltipBuilder.summonMech({
								Name = "Assault Mark III",
								Icon = 94233351519131,
								SpawnTime = 40,
								Health = 2000,
								Range = 30,
								BulletDamage = 15,
								BulletCooldown = 0.12,
								MissileDamage = 50,
								MissileCount = 2,
								MissileCooldown = 3,
								MissileRadius = 2
							}, true)
						}
					}
				},
				{
					{
						Title = "B.O.F",
						Cost = 70000,
						Image = 85900402513558,
						Stats = {
							Attributes = {
								UnitQueues = {
									{
										UnitName = "EvolvedMech3",
										SpawnTime = 40,
										Upgrade = 2,
										UpgradePath = 1
									},
									{ UnitName = "EvolvedMech2", SpawnTime = 35, Upgrade = 1 }
								},
								ShockBarrierLifetime = 60,
								ShockBarrierDamage = 50,
								ShockBarrierStunTime = 1
							}
						},
						Tooltips = {
							TooltipBuilder.blissOfFinality({
								Duration = 60,
								GatlingCount = 5,
								GatlingDamage = 12,
								GatlingCooldown = 0.1,
								MissileDamage = 80,
								MissileCount = 20,
								MissileCooldown = 6,
								MissileRadius = 4,
								LaserDamage = 500,
								LaserTickRate = 0.1,
								LaserDuration = 3.5,
								LaserRadius = 6,
								LaserCooldown = 20,
								Cooldown = 180
							}, true),
							TooltipBuilder.summonMech({
								Name = "Rhino Mark III",
								Icon = 94233351519131,
								SpawnTime = 40,
								Health = 8000,
								Range = 25,
								BulletDamage = 15,
								BulletCooldown = 0.15,
								MissileDamage = 60,
								MissileCount = 2,
								MissileCooldown = 3,
								MissileRadius = 2
							}, true),
							TooltipBuilder.summonMech({
								Name = "F.M.B. Mark II",
								Icon = 77426732596418,
								SpawnTime = 35,
								Health = 5000,
								Range = 22,
								BulletDamage = 9,
								BulletCooldown = 0.19,
								MissileDamage = 20,
								MissileCount = 2,
								MissileCooldown = 3,
								MissileRadius = 2
							}, true)
						}
					},
					{
						Title = "M.A.D",
						Cost = 82500,
						Image = 70864659541051,
						Stats = {
							Attributes = {
								UnitQueues = {
									{ UnitName = "EvolvedMech4", SpawnTime = 50, Upgrade = 0 },
									{
										UnitName = "EvolvedMech3",
										SpawnTime = 40,
										Upgrade = 1,
										UpgradePath = 2
									}
								},
								ShockBarrierLifetime = 20,
								ShockBarrierDamage = 400,
								ShockBarrierStunTime = 0.1
							}
						},
						Tooltips = {
							TooltipBuilder.commanderMech({
								Icon = 113367158519553,
								Health = 7000,
								Range = 35,
								BulletDamage = 15,
								BulletCooldown = 0.1,
								MissileDamage = 125,
								MissileCount = 4,
								MissileCooldown = 5,
								MissileRadius = 2.5,
								ShieldBashDamage = 1111,
								ShieldBashRange = 8.5,
								ShieldBashCooldown = 1.25,
								HealAmount = 3000,
								HealRadius = 6,
								HealCooldown = 8,
								WeaknessPercent = 15,
								WeaknessDuration = 5,
								WeaknessRadius = 4,
								WeaknessCooldown = 20,
								DeathExplosionDamage = 1250,
								DeathExplosionRadius = 20
							}, true),
							TooltipBuilder.emergencyOrder(
								{ LandingDamage = 1000, LandingRadius = 20, Cooldown = 90 },
								true
							),
							TooltipBuilder.summonMech({
								Name = "Iron Storm Mark IV",
								Icon = 102410279748979,
								SpawnTime = 50,
								Health = 6000,
								Range = 30,
								BulletDamage = 45,
								BulletCooldown = 0.1,
								MissileDamage = 50,
								MissileCount = 4,
								MissileCooldown = 3,
								MissileRadius = 2
							}, true),
							TooltipBuilder.summonMech({
								Name = "Dawnmaker Mark III",
								Icon = 94233351519131,
								SpawnTime = 40,
								Health = 2500,
								Range = 35,
								BulletDamage = 15,
								BulletCooldown = 0.15,
								MissileDamage = 160,
								MissileCount = 4,
								MissileCooldown = 2,
								MissileRadius = 2
							}, true)
						}
					}
				}
			}
		}
	},
	Properties = {
		DPS_Display = {
			["Primary Mech DPS"] = DPSBuilder.mech(1),
			["Secondary Mech DPS"] = DPSBuilder.mech(2),
			["Commander Mech DPS"] = DPSBuilder.commanderMech(),
			["Bliss of Finality DPS"] = DPSBuilder.blissOfFinality()
		},
		DisplayName = "Mecha Base",
		EvolvesFrom = "Military Base",
		EvolutionLevel = 20,
		Price = {
			{ Type = Enum2.CurrencyType.Coins, Value = 15000 },
			{ Type = Enum2.CurrencyType.Gems, Value = 6500 }
		},
		Description = "Finality has arrived. Deploy powerful mechas, shock barriers, a commander mecha with support grenades, and an ally from another dimension...",
		Role = Enum2.TowerRole.Defense,
		Preview = {
			FieldOfView = 60,
			TowerRotation = CFrame.Angles(0, -0.7853981633974483, 0),
			TowerOffset = Vector3.new(0, 0.5, 0),
			CameraOffset = CFrame.new(0, 0, 6),
			Icon = 106175585367007,
			Thumbnail = 0,
			BoundarySize = 2.25,
			Height = 0,
			Level = 50,
			Category = Enum2.TowerCategory.Evolved,
			BoundingSize = Vector3.new(0, 0, 0),
			SkinData = {}
		},
		Progression = { MaxLevel = 20, BaseExp = 75, GrowthRate = 1.075 },
		BuyAllLevelsProductId = 3735320333,
		UpgradeUnlockTree = {
			DefaultUnlockedThrough = 4,
			Nodes = {
				Upgrade5A = {
					DisplayName = "Experimental R&D",
					Level = 5,
					Path = 1,
					RequiredTowerLevel = 5,
					Coordinate = { q = 5, r = -1 }
				},
				Upgrade5B = {
					DisplayName = "Streamlined Factories",
					Level = 5,
					Path = 2,
					RequiredTowerLevel = 10,
					Coordinate = { q = 4, r = 1 }
				},
				Upgrade6A = {
					DisplayName = "B.O.F.",
					Level = 6,
					Path = 1,
					RequiredTowerLevel = 15,
					PreviousNode = "Upgrade5A",
					Coordinate = { q = 6, r = -1 }
				},
				Upgrade6B = {
					DisplayName = "M.A.D.",
					Level = 6,
					Path = 2,
					RequiredTowerLevel = 20,
					PreviousNode = "Upgrade5B",
					Coordinate = { q = 5, r = 1 }
				}
			}
		},
		Height = 0,
		Category = Enum2.TowerCategory.Evolved,
		BoundingSize = Vector3.new(0, 0, 0),
		BoundarySize = 4.5,
		SkinData = {}
	}
}