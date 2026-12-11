local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TowerDPS = require(ReplicatedStorage.Shared.Modules.TowerDPS)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Stats = {
		Default = {
			Upgrades = {
				{
					Image = 3280081327,
					Stats = { Cooldown = 2.5, Damage = 40 },
					Title = "Faster Reloading",
					Cost = 650
				},
				{
					Image = 3381734408,
					Stats = {
						Attributes = { Buildzone = 12, RangeBuff = 10 },
						Damage = 74,
						Cooldown = 2.5,
						Extras = { "Allies get a small range boost every wave. (20 secs)" }
					},
					Title = "Intelligence Radio",
					Cost = 2400
				},
				{
					Image = 3381735232,
					Stats = { Damage = 148, Cooldown = 2 },
					Title = "Trained Outlaw",
					Cost = 8500
				},
				{
					Image = 3381735846,
					Stats = {
						Attributes = { CanExplode = true },
						Cooldown = 2,
						Damage = 272,
						Extras = { "Explosive Impact", "25  DMG (Stacks w/ base damage)" }
					},
					Title = "Experimental Weapon of Destruction",
					Cost = 17000
				}
			},
			Defaults = {
				Attributes = {
					CanExplode = false,
					ExplosionRadius = 5,
					ExplosionDamage = 25,
					Buildzone = 0,
					AssistTime = 120,
					RangeBuff = 0
				},
				Limit = 8,
				Price = 2000,
				Range = 50,
				Cooldown = 3,
				Damage = 40,
				Detections = {
					[Enum2.StatusEffect.FlyingDetection] = true,
					[Enum2.StatusEffect.HiddenDetection] = false,
					[Enum2.StatusEffect.LeadDetection] = true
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
		Description = "A long-range cliff tower that deals heavy damage.",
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
			}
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