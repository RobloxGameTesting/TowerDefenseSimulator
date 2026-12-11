local BadgeService = game:GetService("BadgeService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TowerDPS = require(ReplicatedStorage.Shared.Modules.TowerDPS)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Stats = {
		Default = {
			Defaults = {
				Attributes = { MaxAmmo = 6, SpinDuration = 1.25 },
				Cooldown = 1,
				Damage = 4,
				Detections = {
					[Enum2.StatusEffect.FlyingDetection] = false,
					[Enum2.StatusEffect.HiddenDetection] = false,
					[Enum2.StatusEffect.LeadDetection] = false
				},
				Income = 50,
				Price = 550,
				Range = 14,
				Limit = 10
			},
			Upgrades = {
				{
					Cost = 200,
					Image = 4999425200,
					Stats = {
						Attributes = { MaxAmmo = 6, SpinDuration = 1 },
						Cooldown = 0.8,
						Damage = 4,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = false,
							[Enum2.StatusEffect.LeadDetection] = false
						},
						Extras = { "Spin: 1.25 > 1 secs" },
						Income = 50,
						Range = 14.5
					},
					Title = "Steady Hand"
				},
				{
					Cost = 500,
					Image = 5523233366,
					Stats = {
						Attributes = { MaxAmmo = 6, SpinDuration = 1 },
						Cooldown = 0.8,
						Damage = 6,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = false,
							[Enum2.StatusEffect.LeadDetection] = false
						},
						Extras = {},
						Income = 60,
						Range = 16
					},
					Title = "Lucky Shot"
				},
				{
					Cost = 2000,
					Image = 5523231844,
					Stats = {
						Attributes = { MaxAmmo = 6, SpinDuration = 0.75 },
						Cooldown = 0.5,
						Damage = 10,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = false
						},
						Extras = { "Spin: 1 > 0.75 secs" },
						Income = 75,
						Range = 18
					},
					Title = "Faster Instincts"
				},
				{
					Cost = 3500,
					Image = 5523234030,
					Stats = {
						Attributes = { MaxAmmo = 12, SpinDuration = 0.75 },
						Cooldown = 0.25,
						Damage = 10,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = false
						},
						Extras = { "Max Ammo: 6 -> 12" },
						Income = 175,
						Range = 20
					},
					Title = "Double Tap"
				},
				{
					Cost = 7000,
					Image = 5523234990,
					Stats = {
						Attributes = { MaxAmmo = 12, SpinDuration = 0.75 },
						Cooldown = 0.25,
						Damage = 16,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = false
						},
						Extras = { "" },
						Income = 300,
						Range = 20
					},
					Title = "Outlawed"
				}
			}
		},
		Golden = {
			Defaults = {
				Attributes = { MaxAmmo = 6, SpinDuration = 1.5 },
				Cooldown = 1,
				Damage = 4,
				Detections = {
					[Enum2.StatusEffect.FlyingDetection] = false,
					[Enum2.StatusEffect.HiddenDetection] = false,
					[Enum2.StatusEffect.LeadDetection] = false
				},
				Income = 35,
				Price = 600,
				Range = 14,
				Limit = 10
			},
			Upgrades = {
				{
					Cost = 150,
					Image = 5523231844,
					Stats = {
						Attributes = { MaxAmmo = 6, SpinDuration = 1.25 },
						Cooldown = 0.75,
						Damage = 4,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = false,
							[Enum2.StatusEffect.LeadDetection] = false
						},
						Extras = { "Spin: 1.5 -> 1.25 secs" },
						Income = 35,
						Range = 14
					},
					Title = "Headshot Practice"
				},
				{
					Cost = 600,
					Image = 4999425200,
					Stats = {
						Attributes = { MaxAmmo = 6, SpinDuration = 1.25 },
						Cooldown = 0.75,
						Damage = 6,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = false,
							[Enum2.StatusEffect.LeadDetection] = false
						},
						Extras = {},
						Income = 60,
						Range = 16
					},
					Title = "Gold Shot"
				},
				{
					Cost = 1750,
					Image = 5523233366,
					Stats = {
						Attributes = { MaxAmmo = 6, SpinDuration = 1 },
						Cooldown = 0.5,
						Damage = 10,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = false
						},
						Extras = { "Spin: 1.25 > 1 secs" },
						Income = 60,
						Range = 18
					},
					Title = "Faster Instincts"
				},
				{
					Cost = 4750,
					Image = 5523234030,
					Stats = {
						Attributes = { MaxAmmo = 12, SpinDuration = 1 },
						Cooldown = 0.25,
						Damage = 10,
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
					Cost = 9500,
					Image = 5523234990,
					Stats = {
						Attributes = { MaxAmmo = 12, SpinDuration = 1 },
						Cooldown = 0.25,
						Damage = 22,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = false
						},
						Extras = { "" },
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
		Description = "There ain't enough room for the two of us pardner... Gain cash every 6th shot.",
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
			Megalodon = { Icon = 129525988654572, Rarity = Enum2.SkinRarity.Rare },
			Plushie = { Icon = 84617405752906, Rarity = Enum2.SkinRarity.Exclusive },
			["Dark Frost"] = { Icon = 78872525322359, Rarity = Enum2.SkinRarity.Rare },
			["Spring Time"] = { Icon = 127656855808415, Rarity = Enum2.SkinRarity.Legendary },
			["Mecha Bunny"] = { Icon = 74879957860347, Rarity = Enum2.SkinRarity.Legendary },
			["Vampire Hunter"] = { Icon = 0, Rarity = Enum2.SkinRarity.Rare }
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
		BoundingSize = Vector3.new(0, 0, 0)
	}
}