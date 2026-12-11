local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Stats = {
		Default = {
			Upgrades = {
				{
					Image = 3294497195,
					Stats = { Income = 100 },
					Title = "Carrot Farm",
					Cost = 200
				},
				{
					Image = 3294496318,
					Stats = { Income = 225 },
					Title = "Wheat Farm",
					Cost = 600
				},
				{
					Image = 3294498124,
					Stats = { Income = 500 },
					Title = "Tree Farm",
					Cost = 1250
				},
				{
					Image = 3294499153,
					Stats = { Income = 900 },
					Title = "Apple Farm",
					Cost = 2500
				},
				{
					Image = 3294500097,
					Stats = { Income = 1500 },
					Title = "Space Fruit Farm",
					Cost = 4500
				}
			},
			Defaults = {
				Detections = {
					[Enum2.StatusEffect.FlyingDetection] = false,
					[Enum2.StatusEffect.HiddenDetection] = false
				},
				Limit = 10,
				HideTargetingMode = true,
				Price = 300,
				Range = 5,
				Cooldown = 0,
				Damage = 0,
				Income = 60
			}
		}
	},
	Properties = {
		Description = "Earn extra cash per wave. The higher the upgrade, the higher the income.",
		Role = Enum2.TowerRole.Support,
		Price = { Type = Enum2.CurrencyType.Coins, Value = 2000 },
		Class = Enum2.TowerType.Ground,
		SkinData = {
			Arcade = { Icon = 4056868908, Rarity = Enum2.SkinRarity.Rare },
			Vendor = { Icon = 4863529214, Rarity = Enum2.SkinRarity.Exclusive },
			Xmas = { Icon = 4538507361, Rarity = Enum2.SkinRarity.Event },
			Tycoon = { Icon = 5083394605, Rarity = Enum2.SkinRarity.Rare },
			Graveyard = { Icon = 4863529214, Rarity = Enum2.SkinRarity.Event },
			Present = { Icon = 4863529214, Rarity = Enum2.SkinRarity.Exclusive },
			Ducky = { Icon = 4863529214, Rarity = Enum2.SkinRarity.Legendary },
			Crypto = { Icon = 4863529214, Rarity = Enum2.SkinRarity.Legendary },
			Pirate = { Icon = 4088821168, Rarity = Enum2.SkinRarity.Legendary },
			Wasteland = { Icon = 115389901462450, Rarity = Enum2.SkinRarity.Rare },
			Booth = { Icon = 114387520669997, Rarity = Enum2.SkinRarity.Event },
			["Cozy Camp"] = { Icon = 140408163540785, Rarity = Enum2.SkinRarity.Uncommon },
			["Lemonade Stand"] = {
				Icon = 81915340530819,
				Rarity = Enum2.SkinRarity.Rare,
				DisplayName = "Vendor"
			},
			PNG = {
				Icon = 102229660485968,
				Rarity = Enum2.SkinRarity.Uncommon,
				DisplayName = "PNG"
			},
			Discovered = { Icon = 76281484654151, Rarity = Enum2.SkinRarity.Rare },
			Crab = { Icon = 80117562627776, Rarity = Enum2.SkinRarity.Rare },
			["Null Soul"] = { Icon = 0, Rarity = Enum2.SkinRarity.Legendary },
			Cinema = { Icon = 83537140289968, Rarity = Enum2.SkinRarity.Rare },
			["Pot Of Gold"] = { Icon = 113008230083777, Rarity = Enum2.SkinRarity.Common },
			Bunny = { Icon = 122746562897241, Rarity = Enum2.SkinRarity.Uncommon },
			["Void Altar"] = { Icon = 4088821168, Rarity = Enum2.SkinRarity.Common },
			["Popsicle Vendor"] = { Icon = 0, Rarity = Enum2.SkinRarity.Common }
		},
		Preview = {
			FieldOfView = 60,
			TowerRotation = CFrame.Angles(0, 0.7853981633974483, 0),
			TowerOffset = Vector3.new(0, 1, 0),
			CameraOffset = CFrame.new(0, 0, 6),
			Icon = 6883286151,
			Thumbnail = 0
		},
		BoundarySize = 1.75,
		Height = 0,
		Category = Enum2.TowerCategory.Intermediate,
		BoundingSize = Vector3.new(0, 0, 0)
	}
}