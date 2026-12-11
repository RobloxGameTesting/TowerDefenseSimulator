local BadgeService = game:GetService("BadgeService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TowerDPS = require(ReplicatedStorage.Shared.Modules.TowerDPS)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Stats = {
		Default = {
			Defaults = {
				Attributes = {
					CanBlock = false,
					CanStun = false,
					MaxHits = 1,
					ParryCooldown = 0.25,
					ParryLength = 1.25,
					StunLength = 0.65,
					AttackAngle = 80
				},
				Cooldown = 0.65,
				Damage = 6,
				Detections = {
					[Enum2.StatusEffect.FlyingDetection] = false,
					[Enum2.StatusEffect.HiddenDetection] = false,
					[Enum2.StatusEffect.LeadDetection] = false
				},
				Limit = 15,
				Price = 1000,
				Range = 6
			},
			Upgrades = {
				{
					Cost = 350,
					Image = 11415010529,
					Stats = {
						Attributes = {
							CanBlock = false,
							CanStun = false,
							MaxHits = 1,
							ParryCooldown = 0.25,
							ParryLength = 1.25,
							StunLength = 0.65
						},
						Cooldown = 0.65,
						Damage = 8,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = false
						},
						Extras = {},
						Range = 6
					},
					Title = "Night Shift"
				},
				{
					Cost = 1250,
					Image = 11415012702,
					Stats = {
						Attributes = {
							CanBlock = false,
							CanStun = false,
							MaxHits = 1,
							ParryCooldown = 0.25,
							ParryLength = 1.25,
							StunLength = 1.25
						},
						Cooldown = 0.6,
						Damage = 15,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = false
						},
						Extras = {},
						Range = 7
					},
					Title = "Heavier Stick"
				},
				{
					Cost = 4500,
					Image = 11415014676,
					Stats = {
						Attributes = {
							CanBlock = false,
							CanStun = true,
							MaxHits = 1,
							ParryCooldown = 0.25,
							ParryLength = 1.25,
							StunLength = 1.25
						},
						Cooldown = 0.6,
						Damage = 34,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = { "Stuns Enemies Every Hit" },
						Range = 7
					},
					Title = "Stunning Blows"
				},
				{
					Cost = 17500,
					Image = 11415015418,
					Stats = {
						Attributes = {
							CanBlock = true,
							CanStun = true,
							MaxHits = 1,
							ParryCooldown = 0.25,
							ParryLength = 1.25,
							StunLength = 1.75
						},
						Cooldown = 0.5,
						Damage = 80,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = { "Riot Shield: Block Stuns", "Longer Stuns" },
						Range = 7.5
					},
					Title = "Class Foxtrot Defense Level"
				}
			}
		}
	},
	Properties = {
		DPS_Display = { DPS = TowerDPS.CriticalEveryThird },
		Description = "Hit and Stun nearby enemies with a baton! Deals Critical hits every 3rd swing.",
		Role = Enum2.TowerRole.Offense,
		Price = {
			Type = Enum2.CurrencyType.Coins,
			Value = 4000,
			MapLocked = "Pizza Party",
			Eligible = function(p)
				local success, result = pcall(function()
					return BadgeService:UserHasBadgeAsync(p.UserId, 2129234537)
				end)

				return success and result
			end
		},
		Gamepass = { Id = 99570026 },
		Class = Enum2.TowerType.Ground,
		SkinData = {
			Slaughter = { Icon = 4071738215, Rarity = Enum2.SkinRarity.Exclusive },
			Baseball = { Icon = 4629030932, Rarity = Enum2.SkinRarity.Rare },
			Ducky = { Icon = 4629030932, Rarity = Enum2.SkinRarity.Uncommon },
			Pirate = { Icon = 4088821168, Rarity = Enum2.SkinRarity.Rare },
			Galactic = { Icon = 4088821168, Rarity = Enum2.SkinRarity.Rare },
			Masquerade = { Icon = 4088821168, Rarity = Enum2.SkinRarity.Event },
			Isaac = { Icon = 4088821168, Rarity = Enum2.SkinRarity.Legendary },
			Korblox = { Icon = 4088821168, Rarity = Enum2.SkinRarity.Event },
			Fallen = { Icon = 18960948589, Rarity = Enum2.SkinRarity.Rare },
			Freddy = { Icon = 106739389283977, Rarity = Enum2.SkinRarity.Uncommon },
			["Dark Frost"] = { Icon = 137394918093332, Rarity = Enum2.SkinRarity.Uncommon },
			Shark = { Icon = 70941336840822, Rarity = Enum2.SkinRarity.Rare }
		},
		BoundarySize = 1,
		Preview = {
			FieldOfView = 60,
			TowerRotation = CFrame.Angles(0, 3.9269908169872414, 0),
			TowerOffset = Vector3.new(0, 0, 0),
			CameraOffset = CFrame.new(0, 0, 6),
			Icon = 11415034651,
			Thumbnail = 0
		},
		Height = 0,
		Category = Enum2.TowerCategory.Advanced,
		BoundingSize = Vector3.new(0, 0, 0)
	}
}