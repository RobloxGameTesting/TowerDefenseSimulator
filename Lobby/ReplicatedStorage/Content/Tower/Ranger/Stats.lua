local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TowerDPS = require(ReplicatedStorage.Shared.Modules.TowerDPS)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Stats = {
		Default = {
			Upgrades = {
				{
					Image = 3280081327,
					Stats = { Cooldown = 4.75, Damage = 100 },
					Title = "Faster Reloading",
					Cost = 1500
				},
				{
					Image = 3381734408,
					Stats = {
						Attributes = { Buildzone = 12, RangeBuff = 20 },
						Damage = 185,
						Extras = {}
					},
					Tooltips = {
						{
							ButtonText = "Unlocked Range Boost",
							Header = "Stats",
							Content = {
								{ Text = "Allies get a small range boost every wave." },
								{ Text = "Range Buff: 20%" },
								{ Text = "Range Buff Duration: 20s" }
							}
						}
					},
					Title = "Intelligence Radio",
					Cost = 5500
				},
				{
					Image = 3381735232,
					Stats = { Damage = 430, Cooldown = 4.5, Extras = {} },
					Title = "Trained Outlaw",
					Cost = 15750
				},
				{
					Image = 3381735846,
					Stats = {
						Attributes = { CanExplode = true, MaxHits = 1 },
						Cooldown = 8,
						Damage = 700,
						Extras = {}
					},
					Tooltips = {
						{
							ButtonText = "Unlocks Piercing Shot",
							Header = "Stats",
							Content = {
								{
									Text = "Fires an explosive shot that pierces the defense of the enemy hit by it."
								},
								{ Text = "Pierce Damage: 700" },
								{ Text = "Max Hits: 1" }
							}
						}
					},
					Title = "Experimental Weapon of Destruction",
					Cost = 25000
				}
			},
			Defaults = {
				Attributes = {
					CanExplode = false,
					ExplosionRadius = 2.5,
					ExplosionDamage = 700,
					Buildzone = 0,
					AssistTime = 20,
					RangeBuff = 0
				},
				Limit = 8,
				Price = 4500,
				Range = 100,
				Cooldown = 6,
				Damage = 100,
				Detections = {
					[Enum2.StatusEffect.FlyingDetection] = true,
					[Enum2.StatusEffect.HiddenDetection] = false,
					[Enum2.StatusEffect.LeadDetection] = true,
					StunImmune = true
				}
			}
		}
	},
	Properties = {
		DPS_Display = {
			Default = TowerDPS.Default,
			["Impact DPS"] = { Calculate = TowerDPS.Impact, Visible = TowerDPS.HasImpact },
			["Total DPS"] = { Calculate = TowerDPS.DefaultAndImpact, Visible = TowerDPS.HasImpact }
		},
		Description = "Precision is key; a cliff tower that deals exceptional damage at near infinite range. Applies range boosts to nearby allies at the start of each wave.",
		Role = Enum2.TowerRole.Defense,
		Price = { Type = Enum2.CurrencyType.Coins, Value = 12000 },
		Class = Enum2.TowerType.Cliff,
		SkinData = {
			Steampunk = { Icon = "rbxassetid://17746205236", Rarity = Enum2.SkinRarity.Uncommon },
			Partisan = { Icon = 4629030229, Rarity = Enum2.SkinRarity.Uncommon },
			Blue = { Icon = 4863435105, Rarity = Enum2.SkinRarity.Common },
			Bunny = { Icon = 4863434919, Rarity = Enum2.SkinRarity.Event },
			["Gun Gale"] = { Icon = 4863434919, Rarity = Enum2.SkinRarity.Legendary },
			Eclipse = { Icon = 4088821168, Rarity = Enum2.SkinRarity.Event },
			["Black Ops"] = { Icon = 4863435398, Rarity = Enum2.SkinRarity.Common },
			Valentines = { Icon = 4690286866, Rarity = Enum2.SkinRarity.Event },
			Frost = { Icon = 4863434919, Rarity = Enum2.SkinRarity.Event },
			Green = { Icon = 4863434596, Rarity = Enum2.SkinRarity.Common },
			Railgunner = { Icon = 3958401842, Rarity = Enum2.SkinRarity.Legendary },
			Wraith = { Icon = 4497120092, Rarity = Enum2.SkinRarity.Rare },
			["Dark Matter"] = { Icon = 4863434919, Rarity = Enum2.SkinRarity.Rare },
			Classic = { Icon = 4863434919, Rarity = Enum2.SkinRarity.Rare },
			Pumpkin = { Icon = 4863434919, Rarity = Enum2.SkinRarity.Exclusive },
			Phantom = { Icon = 4863434919, Rarity = Enum2.SkinRarity.Rare },
			["Beast Slayer"] = { Icon = 4863434919, Rarity = Enum2.SkinRarity.Event },
			Propellars = { Icon = 4343065951, Rarity = Enum2.SkinRarity.Legendary },
			Badlands = { Icon = 4343065951, Rarity = Enum2.SkinRarity.Rare },
			["5ouls"] = { Icon = 18549607210, Rarity = Enum2.SkinRarity.Rare },
			Frankenstein = { Icon = 123830216490388, Rarity = Enum2.SkinRarity.Uncommon },
			["Mecha Ducky"] = { Icon = 111106612615105, Rarity = Enum2.SkinRarity.Rare },
			Shark = { Icon = 118641195806072, Rarity = Enum2.SkinRarity.Rare },
			Eskimo = {
				Icon = 113205798099757,
				Rarity = Enum2.SkinRarity.Rare,
				DisplayName = "Indigenous"
			},
			Aquatic = { Icon = 0, Rarity = Enum2.SkinRarity.Rare },
			Axolotl = { Icon = 0, Rarity = Enum2.SkinRarity.Uncommon },
			Beach = { Icon = 0, Rarity = Enum2.SkinRarity.Common },
			Banned = { Icon = 0, Rarity = Enum2.SkinRarity.Exclusive }
		},
		Preview = {
			FieldOfView = 60,
			TowerRotation = CFrame.Angles(0, 3.6651914291880923, 0),
			TowerOffset = Vector3.new(0, 0.375, 0),
			CameraOffset = CFrame.new(0, 0, 6),
			Icon = 6883302449,
			Thumbnail = 0
		},
		Height = 0,
		Level = 30,
		Category = Enum2.TowerCategory.Advanced,
		BoundingSize = Vector3.new(0, 0, 0)
	}
}