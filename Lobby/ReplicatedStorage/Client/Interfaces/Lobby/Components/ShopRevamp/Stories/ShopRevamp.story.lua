local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local UILabs = require(ReplicatedStorage.Packages.UILabs)

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local Default = require(ReplicatedStorage.Shared.Data.Shop.Templates.Default)
local parentModule = require(script.Parent.Parent)
local ShopSortUtils = require(ReplicatedStorage.Shared.Modules.ShopSortUtils)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local createElement = React.createElement
local useMemo = React.useMemo

local v = {
	300,
	500,
	750,
	1000,
	1500,
	3000,
	5000,
	15000,
	50000
}

local v2 = {
	emote = {
		300,
		500,
		650,
		750,
		800,
		1000,
		1200,
		1250,
		1500,
		2000,
		2500,
		5000
	},
	nametag = { 500, 1000, 2000, 5000 },
	sticker = { 200, 400, 800, 1500 }
}

local v3 = {
	coins = { minimum = 300, maximum = 50000 },
	gems = { minimum = 100, maximum = 1000 },
	robux = { minimum = 50, maximum = 200 }
}

local v4 = {
	crate = v3,
	emote = {
		coins = { minimum = 300, maximum = 5000 }
	},
	nametag = {
		coins = { minimum = 500, maximum = 5000 }
	},
	skin = v3,
	sticker = {
		coins = { minimum = 200, maximum = 1500 }
	},
	tower = v3
}

local products = {
	{
		id = "COM-6993938940340339126",
		name = "Umbra Plush",
		productType = "Plush",
		description = "A DJ Booth plush with a bonus skin.",
		banner = "FREE SKIN",
		price = "$29.99",
		icon = 103033385642242,
		purchasable = true,
		rewards = {
			{ icon = 107057329781154, text = "Commander Umbra" }
		}
	},
	{
		id = "story-pyromancer-plush",
		name = "Pyromancer Plushie",
		productType = "Plush",
		description = "Includes a Pyromancer skin.",
		price = "$29.99",
		icon = 108943414070457,
		purchasable = true,
		rewards = {
			{ icon = 107057329781154, text = "Plushie Pyromancer Skin" }
		}
	},
	{
		id = "story-cowboy-plush",
		name = "Cowboy Plushie",
		productType = "Plush",
		description = "Includes a Cowboy skin.",
		price = "$29.99",
		icon = 108943414070457,
		purchasable = true,
		rewards = {
			{ icon = 108943414070457, text = "Plushie Cowboy Skin" }
		}
	},
	{
		id = "story-plain-merch",
		name = "TDS Shirt",
		productType = "Apparel",
		description = "A shirt without an in-game reward.",
		price = "$19.99",
		icon = 108943414070457,
		purchasable = true,
		rewards = {}
	}
}

local v5 = {
	{
		name = "Spooky2026",
		displayName = "Hollow Crate",
		category = Enum2.CrateCategory.Robux,
		rarity = Enum2.Rarity.Event,
		description = "Hollow Crate for the 2026 Halloween event",
		icon = "rbxassetid://116682554518868",
		cost = { currency = Enum2.CurrencyType.Robux, id = 3721189891 }
	},
	{
		name = "Basic",
		category = Enum2.CrateCategory.Default,
		rarity = Enum2.Rarity.Common,
		description = "A common skincrate used to unbox very basic skins.",
		icon = "rbxassetid://113280843508206",
		cost = { currency = Enum2.CurrencyType.Coins, value = 500 }
	},
	{
		name = "Beach26",
		displayName = "Beach",
		category = Enum2.CrateCategory.Default,
		rarity = Enum2.Rarity.Event,
		description = "I don't like the sand...",
		icon = "rbxassetid://100652254678254",
		cost = { currency = Enum2.CurrencyType.Coins, value = 4500 }
	},
	{
		name = "Christmas 2025",
		category = Enum2.CrateCategory.Event,
		description = "Merry Christmas 2025!",
		icon = "rbxassetid://108259951104934",
		cost = { currency = Enum2.CurrencyType.Robux, value = 199, id = 3483496487 }
	},
	{
		name = "Coin Crate",
		category = Enum2.CrateCategory.Default,
		description = "description goes here",
		icon = "rbxassetid://131238075963256",
		cost = { currency = Enum2.CurrencyType.Robux, value = 101, id = 3254385585 }
	},
	{
		name = "Cold Front",
		category = Enum2.CrateCategory.Default,
		rarity = Enum2.Rarity.Rare,
		description = "Special delivery from the Arctic! (Skins by MidnightKrystal)",
		icon = "rbxassetid://93047047131191",
		cost = { currency = Enum2.CurrencyType.Coins, value = 3000 }
	},
	{
		name = "Deluxe",
		category = Enum2.CrateCategory.Robux,
		rarity = Enum2.Rarity.Legendary,
		description = "A deluxe skincrate used to unbox the highest quality skins.",
		icon = "rbxassetid://97649681045394",
		cost = { currency = Enum2.CurrencyType.Robux, value = 200, id = 1110639180 }
	},
	{
		name = "Ducky",
		category = Enum2.CrateCategory.Default,
		description = "Quack! Duck skins introduced in the 2022 'Duck Hunting' season.",
		icon = "rbxassetid://131674089256191",
		cost = { currency = Enum2.CurrencyType.Coins, value = 3000 }
	},
	{
		name = "Golden",
		category = Enum2.CrateCategory.Default,
		rarity = Enum2.Rarity.Golden,
		description = "Special skins for: Minigunner, Cowboy, Crook Boss, Pyro, Scout, Soldier, Demoman.",
		icon = "rbxassetid://120721443149165",
		cost = { currency = Enum2.CurrencyType.Coins, value = 50000 }
	},
	{
		name = "High Grade",
		category = Enum2.CrateCategory.Consumables,
		description = "A high-grade consumable crate, HANDLE WITH CAUTION!",
		icon = "rbxassetid://103153842896752",
		cost = { currency = Enum2.CurrencyType.Robux, value = 50, id = 1826105274 }
	},
	{
		name = "Low Grade",
		category = Enum2.CrateCategory.Consumables,
		description = "A low-grade consumable crate, perfect for restocking your inventory!",
		icon = "rbxassetid://98556517737333",
		cost = { currency = Enum2.CurrencyType.Coins, value = 300 }
	},
	{
		name = "Lunar",
		category = Enum2.CrateCategory.Default,
		description = "Lunar New Year Skins!",
		icon = "rbxassetid://116614829554878",
		cost = { currency = Enum2.CurrencyType.Coins, value = 5000 }
	},
	{
		name = "Mid Grade",
		category = Enum2.CrateCategory.Consumables,
		description = "A mid-grade consumable crate, for those who need a little more punch!",
		icon = "rbxassetid://90205718290985",
		cost = { currency = Enum2.CurrencyType.Coins, value = 750 }
	},
	{
		name = "Patriotic",
		category = Enum2.CrateCategory.Default,
		rarity = Enum2.Rarity.Event,
		description = "What's a kilometer?",
		icon = "rbxassetid://70986816701531",
		cost = { currency = Enum2.CurrencyType.Coins, value = 4500 }
	},
	{
		name = "Phantom",
		category = Enum2.CrateCategory.Robux,
		rarity = Enum2.Rarity.Legendary,
		description = "The world's deadliest mercenaries are available for hire!.. for a hefty price!",
		icon = "rbxassetid://128403122630957",
		cost = { currency = Enum2.CurrencyType.Robux, value = 200, id = 1708992019 }
	},
	{
		name = "Pirate",
		category = Enum2.CrateCategory.Default,
		rarity = Enum2.Rarity.Rare,
		description = "🏴‍☠️ Arghhhhhhh! ",
		icon = "rbxassetid://72711417337288",
		cost = { currency = Enum2.CurrencyType.Coins, value = 3500 }
	},
	{
		name = "Premium",
		category = Enum2.CrateCategory.Robux,
		rarity = Enum2.Rarity.Uncommon,
		description = "A premium skincrate used to unbox more complex skins.",
		icon = "rbxassetid://98824537463509",
		cost = { currency = Enum2.CurrencyType.Robux, id = 785567507 }
	},
	{
		name = "Scuba Ops",
		category = Enum2.CrateCategory.Default,
		rarity = Enum2.Rarity.Event,
		description = "Dive deep and double check your oxygen levels!",
		icon = "rbxassetid://71674076269696",
		cost = { currency = Enum2.CurrencyType.Coins, value = 4500 }
	},
	{
		name = "Shamrock",
		category = Enum2.CrateCategory.Event,
		description = "Happy St. Patrick's Day! May the luck of the Irish be with you!",
		icon = "rbxassetid://100932242343325",
		cost = { currency = Enum2.CurrencyType.Coins, value = 5000 }
	},
	{
		name = "Showtime",
		category = Enum2.CrateCategory.Default,
		description = "It's showtime!",
		icon = "rbxassetid://90341129892212",
		cost = { currency = Enum2.CurrencyType.Robux, value = 199, id = 3483496245 }
	},
	{
		name = "Toy",
		category = Enum2.CrateCategory.Default,
		rarity = Enum2.Rarity.Uncommon,
		description = "Who knew cheap plastic and toy blasters could be so deadly?",
		icon = "rbxassetid://84261293876259",
		cost = { currency = Enum2.CurrencyType.Coins, value = 850 }
	},
	{
		name = "UglyCrate",
		category = Enum2.CrateCategory.Default,
		description = "april fools!",
		icon = "rbxassetid://89279656352817",
		cost = { currency = Enum2.CurrencyType.Coins, value = 1 }
	},
	{
		name = "Valentines 2026",
		category = Enum2.CrateCategory.Event,
		description = "Love to all! <3",
		icon = "rbxassetid://128953224115448",
		cost = { currency = Enum2.CurrencyType.Coins, value = 4500 }
	},
	{
		name = "Vigilante",
		category = Enum2.CrateCategory.Default,
		rarity = Enum2.Rarity.Rare,
		description = "Bring justice to Cyber City!",
		icon = "rbxassetid://71368689473799",
		cost = { currency = Enum2.CurrencyType.Coins, value = 3500 }
	},
	{
		name = "Void",
		category = Enum2.CrateCategory.Default,
		rarity = Enum2.Rarity.Rare,
		description = "Event skins for those who live in Hardcore mode. Unbox tactical looks for your roster!",
		icon = "rbxassetid://93473890908656",
		cost = { currency = Enum2.CurrencyType.Gems, value = 1000 }
	}
}

local v6 = {
	{ tower = "Soldier", skin = "Valentines", rarity = "1", locked = true },
	{ tower = "Ace Pilot", skin = "Navy", rarity = "3", locked = true },
	{ tower = "Commander", skin = "Maid", rarity = "4" },
	{ tower = "Pyromancer", skin = "Hazmat", rarity = "1" },
	{ tower = "DJ Booth", skin = "Neon Rave", rarity = "3" },
	{ tower = "Demoman", skin = "Fortress", rarity = "2" },
	{ tower = "Soldier", skin = "Red", rarity = "1" },
	{ tower = "Minigunner", skin = "Trucker", rarity = "4" },
	{ tower = "Medic", skin = "Plague Doctor", rarity = "4" },
	{ tower = "Engineer", skin = "Heartbreak", rarity = "4" },
	{ tower = "Electroshocker", skin = "Hazmat", rarity = "1" },
	{ tower = "Militant", skin = "Classic", rarity = "2" },
	{ tower = "Farm", skin = "Pumpkin", rarity = "3" },
	{ tower = "Freezer", skin = "Mint Choco", rarity = "2" },
	{ tower = "Ranger", skin = "Wraith", rarity = "4" },
	{ tower = "Crook Boss", skin = "Mafia", rarity = "3" },
	{ tower = "Paintballer", skin = "Party", rarity = "1" },
	{ tower = "Trapper", skin = "Classic", rarity = "2" },
	{ tower = "Accelerator", skin = "Mage", rarity = "4" },
	{ tower = "Gatling Gun", skin = "Toy", rarity = "3" },
	{ tower = "EvolvedOperator", skin = "Pirate", rarity = "1" }
}

local v7 = {
	{ tower = "Scout", category = Enum2.TowerCategory.Starter, rarity = "1" },
	{ tower = "Sniper", category = Enum2.TowerCategory.Starter, rarity = "1" },
	{ tower = "Demoman", category = Enum2.TowerCategory.Starter, rarity = "1" },
	{ tower = "Soldier", category = Enum2.TowerCategory.Starter, rarity = "1" },
	{ tower = "Paintballer", category = Enum2.TowerCategory.Starter, rarity = "1" },
	{ tower = "Militant", category = Enum2.TowerCategory.Intermediate, rarity = "2" },
	{ tower = "Farm", category = Enum2.TowerCategory.Intermediate, rarity = "2" },
	{ tower = "Freezer", category = Enum2.TowerCategory.Intermediate, rarity = "2" },
	{ tower = "Shotgunner", category = Enum2.TowerCategory.Intermediate, rarity = "2" },
	{ tower = "Pyromancer", category = Enum2.TowerCategory.Intermediate, rarity = "2" },
	{ tower = "Ranger", category = Enum2.TowerCategory.Advanced, rarity = "3" },
	{ tower = "Minigunner", category = Enum2.TowerCategory.Advanced, rarity = "3" },
	{ tower = "Mortar", category = Enum2.TowerCategory.Advanced, rarity = "3" },
	{ tower = "Electroshocker", category = Enum2.TowerCategory.Advanced, rarity = "3" },
	{ tower = "Commander", category = Enum2.TowerCategory.Advanced, rarity = "3" },
	{
		tower = "Saboteur",
		category = Enum2.TowerCategory.Exclusive,
		rarity = "4",
		gamepassId = 1804464267,
		locked = true,
		unlockRequirement = "Polluted Wasteland II"
	}
}

local v8 = {
	"Smug",
	"Thriller",
	"Classic Party",
	"Footwork",
	"Hotline",
	"Gang Dance",
	"Beggin",
	"Boston Breakdance",
	"Mannrobics",
	"Garry's Dance",
	"Headless",
	"Kazotsky Kick",
	"Distraction",
	"Spring Time",
	"Russian",
	"Cat Dance",
	"Fresh",
	"Floss",
	"Jig",
	"Victory"
}

local v9 = {
	{ name = "Doge Sticker", rarity = "4" },
	{ name = "Noob Sticker", rarity = "2" },
	{ name = "Sunset Sticker", rarity = "3" },
	{ name = "Rich Sticker", rarity = "4" },
	{ name = "EvilHacker Sticker", rarity = "3" },
	{ name = "Inverted Sticker", rarity = "3" },
	{ name = "Orange Sticker", rarity = "1" },
	{ name = "Purple Sticker", rarity = "2" },
	{ name = "Mirror Sticker", rarity = "2" },
	{ name = "SparkleTime Sticker", rarity = "4" },
	{ name = "Frost Sticker", rarity = "3" },
	{ name = "Fire Sticker", rarity = "3" },
	{ name = "Wave Sticker", rarity = "1" },
	{ name = "Golden Sticker", rarity = "4" },
	{ name = "Pizza Sticker", rarity = "1" },
	{ name = "Party Sticker", rarity = "2" },
	{ name = "Skull Sticker", rarity = "3" },
	{ name = "Smile Sticker", rarity = "1" },
	{ name = "Crown Sticker", rarity = "4" },
	{ name = "Bolt Sticker", rarity = "2" }
}

local v10 = {
	{ name = "Doge", rarity = "4" },
	{ name = "Noob", rarity = "2" },
	{ name = "Sunset", rarity = "3" },
	{ name = "Rich", rarity = "4" },
	{ name = "EvilHacker", rarity = "3" },
	{ name = "Inverted", rarity = "3" },
	{ name = "Orange", rarity = "1" },
	{ name = "Purple", rarity = "2" },
	{ name = "Mirror", rarity = "2" },
	{ name = "SparkleTime", rarity = "4" },
	{ name = "Frost", rarity = "3" },
	{ name = "Inferno", rarity = "3" },
	{ name = "Champion", rarity = "4" },
	{ name = "Vintage", rarity = "2" },
	{ name = "Arcade", rarity = "1" },
	{ name = "Glitched", rarity = "4" },
	{ name = "Toxic", rarity = "3" },
	{ name = "Royal", rarity = "4" },
	{ name = "Mirror II", rarity = "2" },
	{ name = "Classic", rarity = "1" }
}

local v11 = {
	[568632682] = 1000,
	[1061465012] = 2500,
	[568632947] = 5000,
	[568633322] = 10000,
	[1110608972] = 100,
	[1110609257] = 500,
	[1110609419] = 1500,
	[1110609533] = 2500
}

local marketplaceData = {
	["gamepass:1804464267"] = { forSale = true, price = 499 },
	["product:3721189891"] = { price = 199 },
	["product:3483496487"] = { price = 199 },
	["product:3254385585"] = { price = 101 },
	["product:1110639180"] = { price = 200 },
	["product:1826105274"] = { price = 50 },
	["product:1708992019"] = { price = 200 },
	["product:785567507"] = { price = 60 },
	["product:3483496245"] = { price = 199 }
}

local function buildShopTemplate()
	local clone = tbl.deepClone(Default)
	local function hydrateComponents(components)
		for _, v12 in components or {} do
			local props = v12.props

			if props and props.rewardStat then
				props.rewardAmount = v11[props.productId]
			end

			if v12.children then
				hydrateComponents(v12.children)
			end
		end
	end

	for _, v12 in clone do
		hydrateComponents(v12.components)
	end

	return clone
end

local function getStoryCoinCost(kind: string, p: number) -- 7 equivalent calls inferred from this helper
	local v12 = v2[kind] or v
	return {
		currency = "Coins",
		value = v12[(p - 1) % #v12 + 1]
	}
end

local function addStoryItems(shopItems, p: string, items, fn, p2: number, flag: boolean, p3, p4: number?)
	local v12 = {}

	for k, item in items do
		if p4 and p4 < k then
			break
		end

		local v13 = fn(item, k)

		if flag then
			v13 = ShopSortUtils.personalizeItem(v13, p2, p3)
		end

		table.insert(v12, v13)
	end

	table.sort(v12, ShopSortUtils.compareItems)

	for k, v13 in v12 do
		shopItems[`{p}_{k}`] = v13
	end
end

local function buildShopItems(playerPosition: number, personalizeItems: boolean, costRangeTreatment: boolean)
	local shopItems = {}
	local v12 = not costRangeTreatment and {} or v4

	addStoryItems(shopItems, "featured", {
		{ type = "tower", tower = "Gladiator", rarity = "4", cost = getStoryCoinCost("tower", 4) }, -- inferred equivalent call
		{
			type = "tower",
			tower = "EvolvedEnforcer",
			rarity = "4",
			cost = { currency = "Coins", value = 15000 },
			costs = {
				{ currency = "Coins", value = 15000 },
				{ currency = "Gems", value = 4750 }
			},
			evolvesFrom = "Shotgunner",
			evolutionLevel = 20
		}
	}, function(p)
		return table.clone(p)
	end, playerPosition, personalizeItems, v12)

	addStoryItems(shopItems, "featured_square", {
		{
			type = "skin",
			tower = v6[1].tower,
			skin = v6[1].skin,
			rarity = v6[1].rarity,
			locked = v6[1].locked
		},
		{ type = "emote", name = v8[1], rarity = "1" },
		{ type = "sticker", name = v9[1].name, rarity = v9[1].rarity },
		{ type = "nametag", name = v10[1].name, rarity = v10[1].rarity },
		{
			type = "skin",
			tower = v6[2].tower,
			skin = v6[2].skin,
			rarity = v6[2].rarity,
			locked = v6[2].locked
		}
	}, function(p, p2)
		local clone = table.clone(p)
		clone.cost = getStoryCoinCost(clone.type, p2 * 2 - 1) -- inferred equivalent call
		return clone
	end, playerPosition, personalizeItems, v12)

	addStoryItems(shopItems, "towers", v7, function(data, p)
		local v13 = {
			type = "tower",
			tower = data.tower,
			category = data.category,
			rarity = data.rarity,
			cost = 0,
			gamepassId = 0,
			locked = 0,
			unlockRequirement = 0
		}
		local cost

		if not data.gamepassId then
			cost = getStoryCoinCost("tower", p) -- inferred equivalent call
		end

		v13.cost = cost
		v13.gamepassId = data.gamepassId
		v13.locked = data.locked
		v13.unlockRequirement = data.unlockRequirement

		if data.gamepassId then
			local v14 = marketplaceData[`gamepass:{data.gamepassId}`]
			v13.personalizationPosition = ShopSortUtils.getItemPosition({
				type = "tower",
				cost = {
					currency = "Robux",
					value = v14 and v14.price
				}
			}, v12)
		end

		return v13
	end, playerPosition, personalizeItems, v12)

	addStoryItems(shopItems, "skins", v6, function(data, p)
		return {
			type = "skin",
			tower = data.tower,
			skin = data.skin,
			rarity = data.rarity,
			cost = getStoryCoinCost("skin", p), -- inferred equivalent call
			locked = data.locked or false
		}
	end, playerPosition, personalizeItems, v12, 15)

	addStoryItems(shopItems, "crates", v5, function(p)
		local clone = table.clone(p)
		clone.type = "crate"
		return clone
	end, playerPosition, personalizeItems, v12)

	addStoryItems(shopItems, "emotes", v8, function(name, p)
		return { type = "emote", name = name, rarity = "1", cost = getStoryCoinCost("emote", p) } -- inferred equivalent call
	end, playerPosition, personalizeItems, v12, 15)

	addStoryItems(shopItems, "stickers", v9, function(p, p2)
		return {
			type = "sticker",
			name = p.name,
			rarity = p.rarity,
			cost = getStoryCoinCost("sticker", p2) -- inferred equivalent call
		}
	end, playerPosition, personalizeItems, v12, 15)

	addStoryItems(shopItems, "tags", v10, function(p, p2)
		return {
			type = "nametag",
			name = p.name,
			rarity = p.rarity,
			cost = getStoryCoinCost("nametag", p2) -- inferred equivalent call
		}
	end, playerPosition, personalizeItems, v12, 15)

	return shopItems
end

local function ShopRevampStory(p)
	local template = useMemo(buildShopTemplate, {})
	local items = useMemo(function()
		return buildShopItems(p.controls.PlayerPosition, p.controls.PersonalizeItems, p.controls.CostRangeTreatment)
	end, { p.controls.CostRangeTreatment, p.controls.PersonalizeItems, p.controls.PlayerPosition })

	return createElement(parentModule, {
		compact = p.controls.Compact,
		onClose = function() end,
		onUnlockRequirementClick = function() end,
		createPurchaseHandler = function()
			return function() end
		end,
		template = template,
		items = items,
		marketplaceData = marketplaceData,
		merch = {
			enabled = p.controls.MerchEnabled,
			loading = p.controls.MerchLoading,
			products = products,
			onPrompt = function() end
		},
		state = { coins = 25000, gems = 1200 }
	})
end

return {
	react = React,
	reactRoblox = ReactRoblox,
	controls = {
		Compact = UILabs.Boolean(false),
		CostRangeTreatment = UILabs.Boolean(true),
		MerchEnabled = UILabs.Boolean(true),
		MerchLoading = UILabs.Boolean(false),
		PersonalizeItems = UILabs.Boolean(true),
		PlayerPosition = UILabs.Slider(0, 0, 1, 0.05)
	},
	story = ShopRevampStory
}