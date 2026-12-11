local parent = script.Parent.Parent
local Types = require(parent.Types)
local Timezone = require(parent.Timezone)

return Types({
	name = "Ducky Revenge",
	icon = 128763197703481,
	cover = 121614796687576,
	home = 0,
	color = Color3.fromRGB(60, 188, 220),
	startsAt = Timezone("EST")(DateTime.fromUniversalTime(2024, 12, 16)),
	endsAt = Timezone("EST")(DateTime.fromUniversalTime(2025, 6, 11)),
	currency = { name = "Duck", icon = 73080911171279 },
	battlepass = 3266852124,
	giftBattlepass = 3266852431,
	gameModeRewards = {
		DuckEvent = {
			default = { maxReward = 500, chance = 0.1 },
			difficulty = {
				Hard = { maxReward = 575, chance = 0.3 },
				Easy = { maxReward = 250, chance = 0.3 }
			}
		},
		Survival = {
			default = { maxReward = 40, chance = 0.3 },
			difficulty = {
				Easy = { maxReward = 125, chance = 0.3 },
				Casual = { maxReward = 225, chance = 0.3 },
				Intermediate = { maxReward = 300, chance = 0.3 },
				Molten = { maxReward = 350, chance = 0.3 },
				Fallen = { maxReward = 525, chance = 0.3 }
			}
		},
		Hardcore = {
			default = { maxReward = 800, chance = 0.3 }
		}
	},
	skipAllProducts = {
		3266904000,
		3266903997,
		3266903993,
		3266903988,
		3266903984,
		3266903981,
		3266903977,
		3266903976,
		3266903973,
		3266903969,
		3266903967,
		3266903963,
		3266903960,
		3266903956,
		3266903951,
		3266903942,
		3266903941,
		3266903938,
		3266903933,
		3266903930,
		3266903923,
		3266903922,
		3266903918,
		3266903914,
		3266903911,
		3266903904,
		3266903898,
		3266903896,
		3266903895,
		3266903889,
		3266903885,
		3266903884,
		3266903880,
		3266903876,
		3266903873,
		3266903868,
		3266903865,
		3266903860,
		3266903856,
		3266903854
	},
	tiers = {
		{
			name = "Rank 1",
			icon = 5870325711,
			product = 3266903705,
			experience = 30,
			rewards = {
				{ type = "stat", stat = "TimescaleTickets", amount = 4, premium = true },
				{ type = "stat", stat = "Experience", amount = 100 }
			}
		},
		{
			name = "Rank 2",
			icon = 5870325711,
			product = 3266903707,
			experience = 80,
			rewards = {
				{ type = "consumable", name = "Ducky Squad", amount = 3, premium = true },
				{ type = "stat", stat = "Coins", amount = 200 }
			}
		},
		{
			name = "Rank 3",
			icon = 5870325711,
			product = 3266903710,
			experience = 150,
			rewards = {
				{ type = "crate", name = "High Grade", amount = 1, premium = true },
				{ type = "consumable", name = "Easter Egg", amount = 3 }
			}
		},
		{
			name = "Rank 4",
			icon = 5870325711,
			product = 3266903716,
			experience = 250,
			rewards = {
				{ type = "stat", stat = "Experience", amount = 200 },
				{ type = "crate", name = "Premium", amount = 1, premium = true }
			}
		},
		{
			name = "Rank 5",
			icon = 5870325711,
			product = 3266903721,
			experience = 370,
			rewards = {
				{ type = "skin", tower = "Demoman", skin = "Ducky" },
				{ type = "sticker", name = "Cool Ducky Trick", premium = true }
			}
		},
		{
			name = "Rank 6",
			icon = 5870325711,
			product = 3266903724,
			experience = 520,
			rewards = {
				{ type = "charm", name = "Nerd Duck", premium = true },
				{ type = "stat", stat = "Coins", amount = 300 }
			}
		},
		{
			name = "Rank 7",
			icon = 5870325711,
			product = 3266903728,
			experience = 700,
			rewards = {
				{ type = "emote", name = "Water The Plant", premium = true },
				{ type = "sticker", name = "Ducky Quack" }
			}
		},
		{
			name = "Rank 8",
			icon = 5870325711,
			product = 3266903733,
			experience = 910,
			rewards = {
				{ type = "consumable", name = "Molten Monster", amount = 1, premium = true },
				{ type = "stat", stat = "SpinTickets", amount = 2 }
			}
		},
		{
			name = "Rank 9",
			icon = 5870325711,
			product = 3266903740,
			experience = 1150,
			rewards = {
				{ type = "emote", name = "Praise The Sun", premium = true },
				{ type = "emote", name = "Happy Feet" }
			}
		},
		{
			name = "Rank 10",
			icon = 5870325711,
			product = 3266903741,
			experience = 1430,
			rewards = {
				{ type = "skin", tower = "Pursuit", skin = "Eggy", premium = true },
				{ type = "skin", tower = "Soldier", skin = "Bunny" }
			}
		},
		{
			name = "Rank 11",
			icon = 5870325711,
			product = 3266903743,
			experience = 1740,
			rewards = {
				{ type = "nametag", name = "BunnyEars", premium = true },
				{ type = "stat", stat = "Experience", amount = 300 }
			}
		},
		{
			name = "Rank 12",
			icon = 5870325711,
			product = 3266903747,
			experience = 2080,
			rewards = {
				{ type = "stat", stat = "TimescaleTickets", amount = 4, premium = true },
				{ type = "stat", stat = "Coins", amount = 350 }
			}
		},
		{
			name = "Rank 13",
			icon = 5870325711,
			product = 3266903750,
			experience = 2460,
			rewards = {
				{ type = "nametag", name = "Birds", premium = true },
				{ type = "consumable", name = "Easter Egg", amount = 10 }
			}
		},
		{
			name = "Rank 14",
			icon = 5870325711,
			product = 3266903754,
			experience = 2870,
			rewards = {
				{ type = "charm", name = "Biologist", premium = true },
				{ type = "nametag", name = "Pastel" }
			}
		},
		{
			name = "Rank 15",
			icon = 5870325711,
			product = 3266903758,
			experience = 3320,
			rewards = {
				{ type = "skin", tower = "Gatling Gun", skin = "Easter", premium = true },
				{ type = "skin", tower = "Ace Pilot", skin = "Easter" }
			}
		},
		{
			name = "Rank 16",
			icon = 5870325711,
			product = 3266903762,
			experience = 3800,
			rewards = {
				{ type = "consumable", name = "Ducky Squad", amount = 3, premium = true },
				{ type = "stat", stat = "Experience", amount = 325 }
			}
		},
		{
			name = "Rank 17",
			icon = 5870325711,
			product = 3266903767,
			experience = 4320,
			rewards = {
				{ type = "consumable", name = "Nuke", amount = 2, premium = true },
				{ type = "stat", stat = "Coins", amount = 400 }
			}
		},
		{
			name = "Rank 18",
			icon = 5870325711,
			product = 3266903772,
			experience = 4870,
			rewards = {
				{ type = "consumable", name = "Molten Monster", amount = 2, premium = true },
				{ type = "stat", stat = "SpinTickets", amount = 4 }
			}
		},
		{
			name = "Rank 19",
			icon = 5870325711,
			product = 3266903774,
			experience = 5460,
			rewards = {
				{ type = "sticker", name = "Lemonade Stand", premium = true },
				{ type = "charm", name = "Cool Duck" }
			}
		},
		{
			name = "Rank 20",
			icon = 5870325711,
			product = 3266903775,
			experience = 6090,
			rewards = {
				{ type = "skin", tower = "Trapper", skin = "Mallard Duck", premium = true },
				{ type = "skin", tower = "Militant", skin = "Easter" }
			}
		},
		{
			name = "Rank 21",
			icon = 5870325711,
			product = 3266903777,
			experience = 6760,
			rewards = {
				{ type = "nametag", name = "Butterflies", premium = true },
				{ type = "stat", stat = "Experience", amount = 350 }
			}
		},
		{
			name = "Rank 22",
			icon = 5870325711,
			product = 3266903782,
			experience = 6760,
			rewards = {
				{ type = "stat", stat = "SpinTickets", amount = 4, premium = true },
				{ type = "stat", stat = "Coins", amount = 500 }
			}
		},
		{
			name = "Rank 23",
			icon = 5870325711,
			product = 3266903785,
			experience = 8210,
			rewards = {
				{ type = "consumable", name = "Molten Monster", amount = 2, premium = true },
				{ type = "sticker", name = "Minigunner Triumph" }
			}
		},
		{
			name = "Rank 24",
			icon = 5870325711,
			product = 3266903786,
			experience = 8990,
			rewards = {
				{ type = "charm", name = "Agent Duck", premium = true },
				{ type = "emote", name = "Wimbleton" }
			}
		},
		{
			name = "Rank 25",
			icon = 5870325711,
			product = 3266903791,
			experience = 9810,
			rewards = {
				{ type = "skin", tower = "Ranger", skin = "Mecha Ducky", premium = true },
				{ type = "skin", tower = "Shotgunner", skin = "Gardener" }
			}
		},
		{
			name = "Rank 26",
			icon = 5870325711,
			product = 3266903792,
			experience = 10670,
			rewards = {
				{ type = "nametag", name = "Verdant", premium = true },
				{ type = "stat", stat = "Experience", amount = 375 }
			}
		},
		{
			name = "Rank 27",
			icon = 5870325711,
			product = 3266903793,
			experience = 11570,
			rewards = {
				{ type = "stat", stat = "TimescaleTickets", amount = 4, premium = true },
				{ type = "stat", stat = "Coins", amount = 650 }
			}
		},
		{
			name = "Rank 28",
			icon = 5870325711,
			product = 3266903798,
			experience = 12510,
			rewards = {
				{ type = "emote", name = "Melted Chocolate", premium = true },
				{ type = "consumable", name = "Ducky Squad", amount = 6 }
			}
		},
		{
			name = "Rank 29",
			icon = 5870325711,
			product = 3266903805,
			experience = 13490,
			rewards = {
				{ type = "sticker", name = "Ducky Doom Chasing", premium = true },
				{ type = "nametag", name = "GlitterBomb" }
			}
		},
		{
			name = "Rank 30",
			icon = 5870325711,
			product = 3266903807,
			experience = 14510,
			rewards = {
				{ type = "skin", tower = "Mortar", skin = "Mecha Ducky", premium = true },
				{ type = "skin", tower = "Minigunner", skin = "Gardener" }
			}
		},
		{
			name = "Rank 31",
			icon = 5870325711,
			product = 3266903813,
			experience = 15580,
			rewards = {
				{ type = "nametag", name = "Sunlight", premium = true },
				{ type = "stat", stat = "Experience", amount = 400 }
			}
		},
		{
			name = "Rank 32",
			icon = 5870325711,
			product = 3266903814,
			experience = 16690,
			rewards = {
				{ type = "crate", name = "Premium", premium = true },
				{ type = "stat", stat = "Coins", amount = 800 }
			}
		},
		{
			name = "Rank 33",
			icon = 5870325711,
			product = 3266903822,
			experience = 17840,
			rewards = {
				{ type = "crate", name = "High Grade", amount = 3, premium = true },
				{ type = "consumable", name = "Molten Monster", amount = 2 }
			}
		},
		{
			name = "Rank 34",
			icon = 5870325711,
			product = 3266903825,
			experience = 19030,
			rewards = {
				{ type = "charm", name = "Bunny", premium = true },
				{ type = "emote", name = "Griddy" }
			}
		},
		{
			name = "Rank 35",
			icon = 5870325711,
			product = 3266903829,
			experience = 20260,
			rewards = {
				{ type = "skin", tower = "Cowboy", skin = "Spring Time", premium = true },
				{ type = "skin", tower = "Crook Boss", skin = "Easter" }
			}
		},
		{
			name = "Rank 36",
			icon = 5870325711,
			product = 3266903836,
			experience = 21540,
			rewards = {
				{ type = "consumable", name = "Molten Monster", amount = 2, premium = true },
				{ type = "stat", stat = "Experience", amount = 500 }
			}
		},
		{
			name = "Rank 37",
			icon = 5870325711,
			product = 3266903841,
			experience = 22860,
			rewards = {
				{ type = "stat", stat = "SpinTickets", amount = 5, premium = true },
				{ type = "stat", stat = "Coins", amount = 1000 }
			}
		},
		{
			name = "Rank 38",
			icon = 5870325711,
			product = 3266903844,
			experience = 24220,
			rewards = {
				{ type = "sticker", name = "Nerd Ducky", premium = true },
				{ type = "nametag", name = "CherryBlossom" }
			}
		},
		{
			name = "Rank 39",
			icon = 5870325711,
			product = 3266903849,
			experience = 25630,
			rewards = {
				{ type = "emote", name = "Bunny Mech", premium = true },
				{ type = "charm", name = "Ducky Doom" }
			}
		},
		{
			name = "Rank 40",
			icon = 5870325711,
			product = 3266903852,
			experience = 27080,
			rewards = {
				{ type = "skin", tower = "Necromancer", skin = "Duck", premium = true },
				{ type = "skin", tower = "Rocketeer", skin = "Duck" }
			}
		}
	}
})