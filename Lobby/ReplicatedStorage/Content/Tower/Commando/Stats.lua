local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local TowerDPS = require(ReplicatedStorage.Shared.Modules.TowerDPS)

return {
	Stats = {
		Default = {
			Upgrades = {
				{
					Image = 119448063654848,
					Stats = {
						Attributes = {
							StunCooldown = 3.5,
							BurstSize = 30,
							BurstCooldown = 0.17,
							Pierce = 2,
							ReloadTime = 2
						},
						Range = 16,
						Damage = 5,
						Cooldown = 0.17,
						Ammo = 30,
						MaxAmmo = 30,
						Extras = {}
					},
					Tooltips = {
						{
							ButtonText = "Upgraded <font color=\"rgb(255,185,0)\"><b>Weapon</b></font>",
							Header = "Weapon Upgrade",
							Content = {
								{ Text = "Reload Time: 2.25 -> 2" }
							}
						}
					},
					Title = "Recon Mission",
					Cost = 935
				},
				{
					Image = 72540829223100,
					Stats = {
						Attributes = {
							StunCooldown = 3.5,
							BurstSize = 45,
							BurstCooldown = 0.14,
							Pierce = 2,
							ReloadTime = 2
						},
						Range = 17.5,
						Damage = 7,
						Cooldown = 0.14,
						Ammo = 45,
						MaxAmmo = 45,
						Extras = {},
						Detections = { [Enum2.StatusEffect.HiddenDetection] = true }
					},
					Tooltips = {
						{
							ButtonText = "Upgraded <font color=\"rgb(255,185,0)\"><b>Weapon</b></font>",
							Header = "Weapon Upgrade",
							Content = {
								{ Text = "Ammo: 30 -> 45" }
							}
						}
					},
					Title = "Titanium Rounds",
					Cost = 2850
				},
				{
					Image = 111526844050563,
					Stats = {
						Attributes = {
							StunCooldown = 3.5,
							BurstSize = 60,
							BurstCooldown = 0.14,
							Pierce = 2,
							ReloadTime = 1.5,
							MissileExpireTime = 80,
							MissileExplosionRadius = 1.5,
							MissileDamage = 275,
							StunTime = 0.5
						},
						Range = 17.5,
						Damage = 14,
						Cooldown = 0.14,
						Ammo = 60,
						MaxAmmo = 60
					},
					Tooltips = {
						{
							ButtonText = "Unlock <font color=\"rgb(255,185,0)\"><b>Concussive Missiles</b></font>",
							Header = "Concussive Missiles",
							Content = {
								{ Text = "Damage: 275" },
								{ Text = "Stun Time: 0.5 Seconds" },
								{ Text = "Radius: 1.5" },
								{ Text = "Cooldown: 20 Seconds" },
								{ Text = "Missile Count: 2" },
								{ Text = "Missile Lifetime: 80" }
							}
						},
						{
							ButtonText = "Upgraded <font color=\"rgb(255,185,0)\"><b>Weapon</b></font>",
							Header = "Weapon Upgrade",
							Content = {
								{ Text = "Reload Time: 2 -> 1.5" },
								{ Text = "Ammo: 45 -> 60" }
							}
						}
					},
					Title = "Jericho Missiles",
					Cost = 8115
				},
				{
					AbilityUpgrades = {
						{
							Name = "Missile",
							Stats = { Interval = 10, MaxAmmo = 4, MissileDamage = 325 }
						}
					},
					Image = 113494545335861,
					Stats = {
						Attributes = {
							StunCooldown = 3.5,
							BurstSize = 80,
							BurstCooldown = 0.1,
							Pierce = 2,
							ReloadTime = 1.25,
							MissileExpireTime = 80,
							MissileExplosionRadius = 1.5,
							MissileDamage = 325,
							StunTime = 1
						},
						Range = 20,
						Damage = 23,
						Cooldown = 0.1,
						Ammo = 80,
						MaxAmmo = 80,
						Extras = {}
					},
					Tooltips = {
						{
							ButtonText = "Upgrade <font color=\"rgb(255,185,0)\"><b>Burst</b></font>",
							Header = "Burst Upgrade",
							Content = {
								{ Text = "Reload Time: 1.5 -> 1.25" },
								{ Text = "Ammo: 60 -> 80" }
							}
						},
						{
							ButtonText = "Upgrade <font color=\"rgb(255,185,0)\"><b>Missile Upgrade</b></font>",
							Header = "Concussive Missiles",
							Content = {
								{ Text = "Missile Count: 2 -> 4" },
								{ Text = "Stun Time: 1 Second" },
								{ Text = "Damage: 325" },
								{ Text = "Radius: 1.5" },
								{ Text = "Cooldown: 10 Seconds" },
								{ Text = "Missile Lifetime: 80" }
							}
						},
						{
							ButtonText = "Upgrade <font color=\"rgb(255,185,0)\"><b>Really Cool Armor</b></font>",
							Content = {
								{ Text = "May or may not be stolen from Area 51" }
							}
						}
					},
					Title = "Death & Taxes",
					Cost = 25000
				}
			},
			Defaults = {
				Attributes = {
					StunCooldown = 3.5,
					BurstSize = 30,
					BurstCooldown = 0.225,
					Pierce = 2,
					ReloadTime = 2.25,
					MissileRangeMultiplier = 2
				},
				Abilities = {
					{
						Name = "Missile",
						Description = "Charge up 1-4 missiles that can be manually deployed at the enemies! Stuns enemies on impact.",
						Cooldown = 20,
						Ammo = 2,
						MaxAmmo = 2,
						Icon = 80456675021529,
						Price = 0,
						Level = 3,
						Debounce = 0
					}
				},
				Detections = { [Enum2.StatusEffect.FlyingDetection] = true },
				Ammo = 30,
				Price = 2150,
				Range = 16,
				Cooldown = 0.225,
				Damage = 5,
				Limit = 8
			}
		}
	},
	Properties = {
		DPS_Display = {
			["Gun DPS"] = TowerDPS.BurstWithReload,
			["Missile DPS"] = TowerDPS.MissileAbility,
			["Total DPS"] = TowerDPS.BurstAndMissileAbility
		},
		Description = "Fires piercing SMGs and manually fires concussive missiles at enemies. Armor and weapons may or may not be stolen from Area 51...",
		Role = Enum2.TowerRole.Offense,
		Class = Enum2.TowerType.Ground,
		SkinData = {
			Pirate = { Icon = 135452131994371, Rarity = Enum2.SkinRarity.Rare },
			Trooper = { Icon = 81411979969960, Rarity = Enum2.SkinRarity.Rare }
		},
		Preview = {
			FieldOfView = 60,
			TowerRotation = CFrame.Angles(0, 3.9269908169872414, 0),
			TowerOffset = Vector3.new(0, 0, 0),
			CameraOffset = CFrame.new(0, 0, 6),
			Icon = 140552401698797,
			Thumbnail = 0
		},
		Height = 0,
		Category = Enum2.TowerCategory.Exclusive,
		BoundingSize = Vector3.new(0, 0, 0)
	}
}