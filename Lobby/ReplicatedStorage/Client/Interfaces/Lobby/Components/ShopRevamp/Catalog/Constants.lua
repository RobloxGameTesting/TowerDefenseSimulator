local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local RarityColors = require(ReplicatedStorage.Shared.Modules.RarityColors)

local Constants = {
	DEFAULT_ITEMS_PER_ROW = 5,
	DEFAULT_SHOP_PRODUCT_SIZE = Enum2.ShopProductSize.Card,
	BOTTOM_BUFFER_SIZE = UDim2.fromScale(1, 0.2),
	SECONDS_PER_DAY = 86400,
	DEFAULT_WINDOW_SIZE = Vector2.new(900, 1000),
	CONTENT_WIDTH_SCALE = 0.8,
	SECTION_WIDTH_SCALE = 0.975,
	PRODUCT_ROW_GAP = 0,
	MAX_RESPONSIVE_ROW_HEIGHT_MULTIPLIER = 1.75,
	MIN_PRODUCT_WIDTH_BY_PRODUCT_SIZE = {
		[Enum2.ShopProductSize.Card] = 134,
		[Enum2.ShopProductSize.Square] = 112,
		[Enum2.ShopProductSize.Featured_Duo] = 220,
		[Enum2.ShopProductSize.Featured_Thirds] = 170,
		[Enum2.ShopProductSize.Currency_Horizontal] = 180,
		[Enum2.ShopProductSize.Currency_Vertical] = 132
	},
	TOWER_CATEGORY_ORDER = {
		Enum2.TowerCategory.Starter,
		Enum2.TowerCategory.Intermediate,
		Enum2.TowerCategory.Advanced,
		Enum2.TowerCategory.Hardcore,
		Enum2.TowerCategory.Exclusive,
		Enum2.TowerCategory.Event,
		Enum2.TowerCategory.Evolved
	},
	CRATE_CATEGORY_ORDER = {
		Enum2.CrateCategory.Robux,
		Enum2.CrateCategory.Default,
		Enum2.CrateCategory.Consumables,
		Enum2.CrateCategory.Event
	},
	CRATE_CATEGORY_COLORS = {
		[Enum2.CrateCategory.Default] = RarityColors[Enum2.SkinRarity.Common],
		[Enum2.CrateCategory.Robux] = RarityColors[Enum2.SkinRarity.Uncommon],
		[Enum2.CrateCategory.Consumables] = RarityColors[Enum2.SkinRarity.Utility],
		[Enum2.CrateCategory.Event] = RarityColors[Enum2.SkinRarity.Event]
	},
	ROW_SIZE_BY_PRODUCT_SIZE = 0,
	RARITY_NAMES = 0
}

local udims = {
	[Enum2.ShopProductSize.Card] = UDim2.fromScale(1, 0.25),
	[Enum2.ShopProductSize.Square] = UDim2.fromScale(1, 0.18),
	[Enum2.ShopProductSize.Featured_Duo] = UDim2.fromScale(1, 0.225),
	[Enum2.ShopProductSize.Featured_Thirds] = UDim2.fromScale(1, 0.15),
	[Enum2.ShopProductSize.Currency_Horizontal] = UDim2.fromScale(1, 0.225),
	[Enum2.ShopProductSize.Currency_Vertical] = UDim2.fromScale(1, 0.225)
}
Constants.ROW_SIZE_BY_PRODUCT_SIZE = udims

Constants.RARITY_NAMES = {
	["1"] = "Common",
	["2"] = "Uncommon",
	["3"] = "Rare",
	["4"] = "Legendary",
	["5"] = "Golden",
	["6"] = "Mythic",
	["7"] = "Ultimate",
	["8"] = "Exclusive",
	["9"] = "Event",
	["10"] = "Developer"
}
return Constants