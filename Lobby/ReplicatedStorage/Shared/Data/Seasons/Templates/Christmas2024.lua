local parent = script.Parent.Parent
local Types = require(parent.Types)
local Timezone = require(parent.Timezone)

return Types({
	name = "Operation I.C.E",
	icon = 128763197703481,
	cover = 139027030887404,
	home = 0,
	color = Color3.fromRGB(60, 188, 220),
	startsAt = Timezone("EST")(DateTime.fromUniversalTime(2024, 12, 16)),
	endsAt = Timezone("EST")(DateTime.fromUniversalTime(2025, 2, 12)),
	currency = { name = "Bell", icon = 84317896446332 },
	battlepass = 2675373652,
	giftBattlepass = 2675460804,
	gameModeRewards = {
		FrostInvasion = {
			default = { maxReward = 500, chance = 0.1 },
			difficulty = {
				Hard = { maxReward = 900, chance = 0.3 },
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
		2675385520,
		2675385521,
		2675385531,
		2675385532,
		2675385537,
		2675385538,
		2675385539,
		2675385540,
		2675385541,
		2675385542,
		2675385545,
		2675385553,
		2675385557,
		2675385563,
		2675385567,
		2675385568,
		2675385569,
		2675385572,
		2675385574,
		2675385577,
		2675385579,
		2675385580,
		2675385582,
		2675385583,
		2675385589,
		2675385590,
		2675385594,
		2675385597,
		2675385598,
		2675385600,
		2675385602,
		2675385604,
		2675385605,
		2675385610,
		2675385616,
		2675385621,
		2675385624,
		2675385626,
		2675385627,
		2675385631
	},
	tiers = {
		{
			name = "Rank 1",
			icon = 5870325711,
			product = 2675385421,
			experience = 30,
			rewards = {
				{ type = "emote", name = "Jolly Tree", premium = true },
				{ type = "sticker", name = "Chilly" }
			}
		},
		{
			name = "Rank 2",
			icon = 5870325711,
			product = 2675385422,
			experience = 80,
			rewards = {
				{ type = "crate", name = "Holiday Crate", amount = 5, premium = true },
				{ type = "stat", stat = "Experience", amount = 50 }
			}
		},
		{
			name = "Rank 3",
			icon = 5870325711,
			product = 2675385423,
			experience = 150,
			rewards = {
				{ type = "crate", name = "High Grade", amount = 3, premium = true },
				{ type = "stat", stat = "Coins", amount = 100 }
			}
		},
		{
			name = "Rank 4",
			icon = 5870325711,
			product = 2675385424,
			experience = 250,
			rewards = {
				{ type = "crate", name = "Holiday Crate", amount = 3 },
				{ type = "nametag", name = "Reindeer", premium = true }
			}
		},
		{
			name = "Rank 5",
			icon = 5870325711,
			product = 2675385427,
			experience = 370,
			rewards = {
				{ type = "skin", tower = "Sniper", skin = "Frost Legion" },
				{ type = "sticker", name = "Goofy Sledger", premium = true }
			}
		},
		{
			name = "Rank 6",
			icon = 5870325711,
			product = 2675385428,
			experience = 520,
			rewards = {
				{ type = "charm", name = "Snowballer", premium = true },
				{ type = "stat", stat = "Experience", amount = 75 }
			}
		},
		{
			name = "Rank 7",
			icon = 5870325711,
			product = 2675385430,
			experience = 700,
			rewards = {
				{ type = "emote", name = "Double Chunk Cookie", premium = true },
				{ type = "stat", stat = "Experience", amount = 150 }
			}
		},
		{
			name = "Rank 8",
			icon = 5870325711,
			product = 2675385433,
			experience = 910,
			rewards = {
				{ type = "consumable", name = "Molten Monster", amount = 1, premium = true },
				{ type = "stat", stat = "SpinTickets", amount = 2 }
			}
		},
		{
			name = "Rank 9",
			icon = 5870325711,
			product = 2675385436,
			experience = 1150,
			rewards = {
				{ type = "stat", stat = "SpinTickets", amount = 4, premium = true },
				{ type = "emote", name = "Chilly" }
			}
		},
		{
			name = "Rank 10",
			icon = 5870325711,
			product = 2675385439,
			experience = 1430,
			rewards = {
				{ type = "skin", tower = "Crook Boss", skin = "Dark Frost", premium = true },
				{ type = "skin", tower = "Soldier", skin = "Dark Frost" }
			}
		},
		{
			name = "Rank 11",
			icon = 5870325711,
			product = 2675385444,
			experience = 1740,
			rewards = {
				{ type = "nametag", name = "Blizzard", premium = true },
				{ type = "stat", stat = "Experience", amount = 100 }
			}
		},
		{
			name = "Rank 12",
			icon = 5870325711,
			product = 2675385446,
			experience = 2080,
			rewards = {
				{ type = "stat", stat = "TimescaleTickets", amount = 4, premium = true },
				{ type = "stat", stat = "Coins", amount = 200 }
			}
		},
		{
			name = "Rank 13",
			icon = 5870325711,
			product = 2675385448,
			experience = 2460,
			rewards = {
				{ type = "crate", name = "Premium", premium = true },
				{ type = "crate", name = "Holiday Crate", amount = 5 }
			}
		},
		{
			name = "Rank 14",
			icon = 5870325711,
			product = 2675385449,
			experience = 2870,
			rewards = {
				{ type = "charm", name = "Elementalist", premium = true },
				{ type = "nametag", name = "Gingerbread" }
			}
		},
		{
			name = "Rank 15",
			icon = 5870325711,
			product = 2675385453,
			experience = 3320,
			rewards = {
				{ type = "skin", tower = "Warden", skin = "Dark Frost", premium = true },
				{ type = "skin", tower = "Freezer", skin = "Frost Legion" }
			}
		},
		{
			name = "Rank 16",
			icon = 5870325711,
			product = 2675385456,
			experience = 3800,
			rewards = {
				{ type = "consumable", name = "Blizzard Bomb", amount = 4, premium = true },
				{ type = "stat", stat = "Experience", amount = 125 }
			}
		},
		{
			name = "Rank 17",
			icon = 5870325711,
			product = 2675385458,
			experience = 4320,
			rewards = {
				{ type = "consumable", name = "Nuke", amount = 2, premium = true },
				{ type = "stat", stat = "Coins", amount = 250 }
			}
		},
		{
			name = "Rank 18",
			icon = 5870325711,
			product = 2675385460,
			experience = 4870,
			rewards = {
				{ type = "consumable", name = "Molten Monster", amount = 2, premium = true },
				{ type = "stat", stat = "SpinTickets", amount = 4 }
			}
		},
		{
			name = "Rank 19",
			icon = 5870325711,
			product = 2675385461,
			experience = 5460,
			rewards = {
				{ type = "sticker", name = "Elf Present", premium = true },
				{ type = "stat", stat = "Coins", amount = 200 }
			}
		},
		{
			name = "Rank 20",
			icon = 5870325711,
			product = 2675385464,
			experience = 6090,
			rewards = {
				{ type = "skin", tower = "Mortar", skin = "Dark Frost", premium = true },
				{ type = "skin", tower = "Farm", skin = "Cozy Camp" }
			}
		},
		{
			name = "Rank 21",
			icon = 5870325711,
			product = 2675385466,
			experience = 6760,
			rewards = {
				{ type = "nametag", name = "Aurora", premium = true },
				{ type = "stat", stat = "Experience", amount = 150 }
			}
		},
		{
			name = "Rank 22",
			icon = 5870325711,
			product = 2675385470,
			experience = 6760,
			rewards = {
				{ type = "stat", stat = "SpinTickets", amount = 4, premium = true },
				{ type = "stat", stat = "Coins", amount = 300 }
			}
		},
		{
			name = "Rank 23",
			icon = 5870325711,
			product = 2675385471,
			experience = 8210,
			rewards = {
				{ type = "consumable", name = "Molten Monster", amount = 2, premium = true },
				{ type = "crate", name = "Holiday Crate", amount = 1 }
			}
		},
		{
			name = "Rank 24",
			icon = 5870325711,
			product = 2675385474,
			experience = 8990,
			rewards = {
				{ type = "charm", name = "Frost Spirit", premium = true },
				{ type = "emote", name = "Snowman" }
			}
		},
		{
			name = "Rank 25",
			icon = 5870325711,
			product = 2675385477,
			experience = 9810,
			rewards = {
				{ type = "skin", tower = "Cowboy", skin = "Dark Frost", premium = true },
				{ type = "skin", tower = "Trapper", skin = "Dark Frost" }
			}
		},
		{
			name = "Rank 26",
			icon = 5870325711,
			product = 2675385478,
			experience = 10670,
			rewards = {
				{ type = "nametag", name = "Firework", premium = true },
				{ type = "stat", stat = "Experience", amount = 125 }
			}
		},
		{
			name = "Rank 27",
			icon = 5870325711,
			product = 2675385481,
			experience = 11570,
			rewards = {
				{ type = "stat", stat = "TimescaleTickets", amount = 4, premium = true },
				{ type = "stat", stat = "Coins", amount = 350 }
			}
		},
		{
			name = "Rank 28",
			icon = 5870325711,
			product = 2675385482,
			experience = 12510,
			rewards = {
				{ type = "emote", name = "Caroling", premium = true },
				{ type = "crate", name = "Holiday Crate", amount = 8 }
			}
		},
		{
			name = "Rank 29",
			icon = 5870325711,
			product = 2675385484,
			experience = 13490,
			rewards = {
				{ type = "sticker", name = "Frost Spirit", premium = true },
				{ type = "nametag", name = "MeltingIce" }
			}
		},
		{
			name = "Rank 30",
			icon = 5870325711,
			product = 2675385487,
			experience = 14510,
			rewards = {
				{ type = "skin", tower = "Electroshocker", skin = "Dark Frost", premium = true },
				{ type = "skin", tower = "Minigunner", skin = "Nutcracker" }
			}
		},
		{
			name = "Rank 31",
			icon = 5870325711,
			product = 2675385493,
			experience = 15580,
			rewards = {
				{ type = "nametag", name = "Northstar", premium = true },
				{ type = "stat", stat = "Experience", amount = 200 }
			}
		},
		{
			name = "Rank 32",
			icon = 5870325711,
			product = 2675385498,
			experience = 16690,
			rewards = {
				{ type = "crate", name = "Premium", premium = true },
				{ type = "stat", stat = "Coins", amount = 400 }
			}
		},
		{
			name = "Rank 33",
			icon = 5870325711,
			product = 2675385500,
			experience = 17840,
			rewards = {
				{ type = "crate", name = "High Grade", amount = 3, premium = true },
				{ type = "consumable", name = "Molten Monster", amount = 2 }
			}
		},
		{
			name = "Rank 34",
			icon = 5870325711,
			product = 2675385501,
			experience = 19030,
			rewards = {
				{ type = "charm", name = "Cultist Ramiel", premium = true },
				{ type = "emote", name = "Sleigh Ride" }
			}
		},
		{
			name = "Rank 35",
			icon = 5870325711,
			product = 2675385503,
			experience = 20260,
			rewards = {
				{ type = "skin", tower = "Engineer", skin = "Dark Frost", premium = true },
				{ type = "skin", tower = "Commander", skin = "Santa" }
			}
		},
		{
			name = "Rank 36",
			icon = 5870325711,
			product = 2675385505,
			experience = 21540,
			rewards = {
				{ type = "consumable", name = "Molten Monster", amount = 2, premium = true },
				{ type = "stat", stat = "Experience", amount = 250 }
			}
		},
		{
			name = "Rank 37",
			icon = 5870325711,
			product = 2675385507,
			experience = 22860,
			rewards = {
				{ type = "stat", stat = "SpinTickets", amount = 5, premium = true },
				{ type = "stat", stat = "Coins", amount = 500 }
			}
		},
		{
			name = "Rank 38",
			icon = 5870325711,
			product = 2675385509,
			experience = 24220,
			rewards = {
				{ type = "sticker", name = "Krampus", premium = true },
				{ type = "nametag", name = "StarryNight" }
			}
		},
		{
			name = "Rank 39",
			icon = 5870325711,
			product = 2675385515,
			experience = 25630,
			rewards = {
				{ type = "emote", name = "Snowball", premium = true },
				{ type = "charm", name = "Frost Commander" }
			}
		},
		{
			name = "Rank 40",
			icon = 5870325711,
			product = 2675385519,
			experience = 27080,
			rewards = {
				{ type = "skin", tower = "Mercenary Base", skin = "Frost Legion", premium = true },
				{ type = "skin", tower = "Brawler", skin = "Rudolph" }
			}
		}
	}
})