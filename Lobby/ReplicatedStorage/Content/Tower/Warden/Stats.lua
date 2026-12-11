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
					ParryCooldown = 8,
					ParryLength = 1,
					MaxHits = 1,
					CritMult = 1.5,
					StunLength = 0.5,
					AttackAngle = 80
				},
				Cooldown = 0.6,
				Damage = 12,
				Detections = {
					[Enum2.StatusEffect.FlyingDetection] = false,
					[Enum2.StatusEffect.HiddenDetection] = false,
					[Enum2.StatusEffect.LeadDetection] = false
				},
				Limit = 12,
				Price = 1850,
				Range = 6.5
			},
			Upgrades = {
				{
					Cost = 975,
					Image = 11415010529,
					Stats = {
						Attributes = {
							CanBlock = false,
							CanStun = false,
							ParryCooldown = 8,
							ParryLength = 1,
							MaxHits = 1,
							CritMult = 1.75,
							StunLength = 0.5
						},
						Cooldown = 0.6,
						Damage = 17,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = false
						},
						Extras = { "Critical Hit Multiplier: 1.5x > 1.75x" },
						Range = 7
					},
					Tooltips = {
						{
							ButtonText = "Part 1: <font color=\"rgb(255,185,0)\"><b>Warden Job Interview</b></font>",
							Content = {
								{
									Text = "Warden, if you want to keep this job, you must spend five waves at Wox's."
								}
							}
						}
					},
					Title = "Night Shift"
				},
				{
					Cost = 1987,
					Image = 11415012702,
					Stats = {
						Attributes = {
							CanBlock = false,
							CanStun = false,
							ParryCooldown = 8,
							ParryLength = 1,
							MaxHits = 1,
							CritMult = 1.75,
							StunLength = 0.75
						},
						Cooldown = 0.55,
						Damage = 28,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = { "Stun Time: 0.5s > 0.75s" },
						Range = 7
					},
					Tooltips = {
						{
							ButtonText = "Part 2: <font color=\"rgb(255,185,0)\"><b>Warden Job Interview</b></font>",
							Content = {
								{
									Text = "Uhm, okay, sounds simple enough... can I bring my Hacker to the location?"
								}
							}
						}
					},
					Title = "Heavier Stick"
				},
				{
					Cost = 5750,
					Image = 11415014676,
					Stats = {
						Attributes = {
							CanBlock = false,
							CanStun = true,
							ParryCooldown = 8,
							ParryLength = 1,
							MaxHits = 1,
							CritMult = 2,
							StunLength = 0.75
						},
						Cooldown = 0.45,
						Damage = 48,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = { "Now stuns Enemies Every Hit", "Critical Hit Multiplier: 1.75x > 2x" },
						Range = 7.5
					},
					Tooltips = {
						{
							ButtonText = "Part 3: <font color=\"rgb(255,185,0)\"><b>Warden Job Interview</b></font>",
							Content = {
								{
									Text = "Yes, that's fine. But don't be mistaken, this isn't some kind of Tower Defense Simulator."
								}
							}
						}
					},
					Title = "Stunning Blows"
				},
				{
					Cost = 16500,
					Image = 11415015418,
					Stats = {
						Attributes = {
							CanBlock = true,
							CanStun = true,
							MaxHits = 1,
							CritMult = 3,
							ParryCooldown = 6,
							ParryLength = 1,
							StunLength = 1.25,
							ParryDamageBuff = 100,
							ParryBuffTime = 6
						},
						Cooldown = 0.45,
						Damage = 80,
						Detections = {
							[Enum2.StatusEffect.FlyingDetection] = false,
							[Enum2.StatusEffect.HiddenDetection] = true,
							[Enum2.StatusEffect.LeadDetection] = true
						},
						Extras = { "Stun Time: 1.25s > 1.5s", "Critical Hit Multiplier: 2x > 3x" },
						Range = 8.5
					},
					Tooltips = {
						{
							ButtonText = "Unlocks <font color=\"rgb(255,185,0)\"><b>Riot Shield</b></font>",
							Content = {
								{
									Text = "Parries stuns and grants self temporary stun immunity and a damage buff!"
								},
								{ Text = "Parry Duration: 1s" },
								{ Text = "Parry Cooldown: 6s" },
								{ Text = "Parry Damage Buff: 100%" },
								{
									Text = "Parry Buff Time: 6s (Stun Immune & Damage Buff Duration)"
								}
							}
						},
						{
							ButtonText = "Part 4: <font color=\"rgb(255,185,0)\"><b>Warden Job Interview</b></font>",
							Content = {
								{ Text = "I understand.. believe me, your souls are truly lost." }
							}
						}
					},
					Title = "Class Foxtrot Defense Level"
				}
			}
		}
	},
	Properties = {
		DPS_Display = { DPS = TowerDPS.CriticalEveryThird },
		Description = "Hit and Stun nearby enemies with a baton! Crits every 3rd hit and parries oncoming stun attacks at max level!",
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
			Patriotic = { Icon = 0, Rarity = Enum2.SkinRarity.Legendary },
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
			Shark = { Icon = 70941336840822, Rarity = Enum2.SkinRarity.Rare },
			Shamrock = { Icon = 81691471922457, Rarity = Enum2.SkinRarity.Uncommon },
			Bunny = { Icon = 88016690050740, Rarity = Enum2.SkinRarity.Common },
			Amalgamation = { Icon = 4088821168, Rarity = Enum2.SkinRarity.Legendary }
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