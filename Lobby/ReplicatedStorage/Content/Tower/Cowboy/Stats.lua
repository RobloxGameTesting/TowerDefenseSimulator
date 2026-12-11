local BadgeService = game:GetService("BadgeService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TowerDPS = require(ReplicatedStorage.Shared.Modules.TowerDPS)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Stats = {
		Default = {
			Defaults = {
				Attributes = { MaxAmmo = 6, SpinDuration = 2 },
				Cooldown = 1,
				Damage = 3,
				Detections = {
					[Enum2.StatusEffect.FlyingDetection] = false,
					[Enum2.StatusEffect.HiddenDetection] = false,
					[Enum2.StatusEffect.LeadDetection] = false
				},
				Income = 30,
				Price = 550,
				Range = 13,
				Limit = 12
			},
			Upgrades = {
				{
					Cost = 200,
					Image = 5523233366,
					Stats = {
						Attributes = { MaxAmmo = 6, SpinDuration = 1.25 },
						Cooldown = 0.9,
						Damage = 3,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = false,
							[Enum2.StatusEffect.LeadDetection] = false
						},
						Extras = { "Spin Time: 2s -> 1.25s" },
						Income = 30,
						Range = 15
					},
					Title = "Steady Hand"
				},
				{
					Cost = 600,
					Image = 4999425200,
					Stats = {
						Attributes = { MaxAmmo = 6, SpinDuration = 1.25 },
						Cooldown = 0.9,
						Damage = 5,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = false,
							[Enum2.StatusEffect.LeadDetection] = false
						},
						Extras = { "" },
						Income = 50,
						Range = 15
					},
					Title = "Lucky Shot"
				},
				{
					Cost = 2000,
					Image = 5523231844,
					Stats = {
						Attributes = { MaxAmmo = 6, SpinDuration = 1 },
						Cooldown = 0.6,
						Damage = 10,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = false
						},
						Extras = { "Spin Time: 1.25s -> 1s" },
						Income = 50,
						Range = 17.5
					},
					Title = "Deadly Precision"
				},
				{
					Cost = 3000,
					Image = 5523234030,
					Stats = {
						Attributes = { MaxAmmo = 12, SpinDuration = 1 },
						Cooldown = 0.35,
						Damage = 10,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = false
						},
						Extras = { "Max Ammo: 6 -> 12" },
						Income = 125,
						Range = 20
					},
					Title = "Double Tap"
				},
				{
					Cost = 7777,
					Image = 5523234990,
					Stats = {
						Attributes = { MaxAmmo = 12, SpinDuration = 1 },
						Cooldown = 0.35,
						Damage = 24,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = false
						},
						Extras = { "" },
						Income = 185,
						Range = 20
					},
					Title = "Outlawed"
				}
			}
		},
		Golden = {
			Defaults = {
				Attributes = { MaxAmmo = 6, SpinDuration = 2 },
				Cooldown = 0.9,
				Damage = 3,
				Detections = {
					[Enum2.StatusEffect.FlyingDetection] = false,
					[Enum2.StatusEffect.HiddenDetection] = false,
					[Enum2.StatusEffect.LeadDetection] = false
				},
				Income = 35,
				Price = 600,
				Range = 13,
				Limit = 12
			},
			Upgrades = {
				{
					Cost = 200,
					Image = 5523231844,
					Stats = {
						Attributes = { MaxAmmo = 6, SpinDuration = 1.5 },
						Cooldown = 0.75,
						Damage = 3,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = false,
							[Enum2.StatusEffect.LeadDetection] = false
						},
						Extras = { "Spin Time: 2s -> 1.5s" },
						Income = 35,
						Range = 15
					},
					Title = "Headshot Practice"
				},
				{
					Cost = 650,
					Image = 4999425200,
					Stats = {
						Attributes = { MaxAmmo = 6, SpinDuration = 1.5 },
						Cooldown = 0.75,
						Damage = 5,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = false,
							[Enum2.StatusEffect.LeadDetection] = false
						},
						Extras = { "" },
						Income = 60,
						Range = 15
					},
					Title = "Gold Shot"
				},
				{
					Cost = 2400,
					Image = 5523233366,
					Stats = {
						Attributes = { MaxAmmo = 6, SpinDuration = 1.25 },
						Cooldown = 0.6,
						Damage = 12,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = false
						},
						Extras = { "Spin Time: 1.5s -> 1.25s" },
						Income = 60,
						Range = 17.5
					},
					Title = "Deadly Precision"
				},
				{
					Cost = 4250,
					Image = 5523234030,
					Stats = {
						Attributes = { MaxAmmo = 12, SpinDuration = 1.25 },
						Cooldown = 0.3,
						Damage = 12,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = false
						},
						Extras = { "Max Ammo: 6 -> 12" },
						Income = 150,
						Range = 20
					},
					Title = "Double Tap II"
				},
				{
					Cost = 9750,
					Image = 5523234990,
					Stats = {
						Attributes = { MaxAmmo = 12, SpinDuration = 1 },
						Cooldown = 0.3,
						Damage = 26,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = false
						},
						Extras = { "Spin Time: 1.25s -> 1s" },
						Income = 225,
						Range = 20
					},
					Title = "Wildest Of The West"
				}
			}
		}
	},
	Properties = {
		DPS_Display = { DPS = TowerDPS.SpinAmmo },
		Description = "There ain't enough room for the two of us pardner... Gains cash on reload.",
		Role = Enum2.TowerRole.Offense,
		Price = {
			Type = Enum2.CurrencyType.Coins,
			Value = 4000,
			MapLocked = "Badlands II",
			Eligible = function(p)
				local success, result = pcall(function()
					return BadgeService:UserHasBadgeAsync(p.UserId, 2128794382)
				end)

				return success and result
			end
		},
		Class = Enum2.TowerType.Ground,
		SkinData = {
			Patriotic = { Icon = 0, Rarity = Enum2.SkinRarity.Legendary },
			Redemption = { Icon = 4592593282, Rarity = Enum2.SkinRarity.Rare },
			Cop = { Icon = 6883278889, Rarity = Enum2.SkinRarity.Common },
			Pumpkin = { Icon = 4134096662, Rarity = Enum2.SkinRarity.Event },
			Cyberpunk = { Icon = 6883278889, Rarity = Enum2.SkinRarity.Legendary },
			Retired = { Icon = 6883278889, Rarity = Enum2.SkinRarity.Legendary },
			Golden = { Icon = 4592593400, Rarity = Enum2.SkinRarity.Golden },
			Kasodus = { Icon = 5083320368, Rarity = Enum2.SkinRarity.Uncommon },
			Noir = { Icon = 6883278889, Rarity = Enum2.SkinRarity.Uncommon },
			Bandit = { Icon = 4592593126, Rarity = Enum2.SkinRarity.Rare },
			Agent = { Icon = 4592593126, Rarity = Enum2.SkinRarity.Rare },
			Badlands = { Icon = 4592593126, Rarity = Enum2.SkinRarity.Exclusive },
			Valentines = { Icon = 4592593126, Rarity = Enum2.SkinRarity.Rare },
			Holiday = { Icon = 4592593126, Rarity = Enum2.SkinRarity.Event },
			Ducky = { Icon = 4592593126, Rarity = Enum2.SkinRarity.Rare },
			Masquerade = { Icon = 4592593126, Rarity = Enum2.SkinRarity.Event },
			["Bounty Hunter"] = { Icon = 4592593126, Rarity = Enum2.SkinRarity.Legendary },
			Fallen = { Icon = 18848220133, Rarity = Enum2.SkinRarity.Rare },
			Megalodon = {
				Icon = 129525988654572,
				Rarity = Enum2.SkinRarity.Rare,
				DisplayName = "MegaBit"
			},
			Plushie = { Icon = 84617405752906, Rarity = Enum2.SkinRarity.Exclusive },
			["Dark Frost"] = { Icon = 78872525322359, Rarity = Enum2.SkinRarity.Rare },
			["Spring Time"] = { Icon = 127656855808415, Rarity = Enum2.SkinRarity.Legendary },
			["Mecha Bunny"] = { Icon = 74879957860347, Rarity = Enum2.SkinRarity.Legendary },
			["Vampire Hunter"] = { Icon = 0, Rarity = Enum2.SkinRarity.Rare },
			Shamrock = { Icon = 83616737653895, Rarity = Enum2.SkinRarity.Common },
			["Most Wanted"] = { Icon = 0, Rarity = Enum2.SkinRarity.Rare },
			Eclipse = { Icon = 0, Rarity = Enum2.SkinRarity.Common }
		},
		Gamepass = { Id = 90119024 },
		Preview = {
			FieldOfView = 60,
			TowerRotation = CFrame.Angles(0, 3.9269908169872414, 0),
			TowerOffset = Vector3.new(0, 0, 0),
			CameraOffset = CFrame.new(0, 0, 6),
			Icon = 6883278889,
			Thumbnail = 0
		},
		Height = 0,
		Category = Enum2.TowerCategory.Advanced,
		BoundarySize = 1.25,
		BoundingSize = Vector3.new(0, 0, 0)
	}
}