local parent = script.Parent.Parent
local Types = require(parent.Types)
local Timezone = require(parent.Timezone)

return Types({
	name = "The Final Act",
	icon = 103511254538257,
	cover = 110571403559962,
	home = 0,
	color = Color3.fromRGB(220, 60, 60),
	startsAt = Timezone("EST")(DateTime.fromUniversalTime(2025, 12, 19, 20, 30)),
	endsAt = Timezone("EST")(DateTime.fromUniversalTime(2026, 2, 9, 16, 0, 0)),
	currency = { name = "SnowCharm", icon = 128884225767916 },
	battlepass = 3483803236,
	giftBattlepass = 3483803229,
	skipAllProducts = {
		3483803646,
		3483803639,
		3483803637,
		3483803628,
		3483803624,
		3483803620,
		3483803613,
		3483803608,
		3483803604,
		3483803598,
		3483803588,
		3483803583,
		3483803581,
		3483803576,
		3483803569,
		3483803566,
		3483803562,
		3483803556,
		3483803555,
		3483803553,
		3483803546,
		3483803541,
		3483803537,
		3483803536,
		3483803532,
		3483803528,
		3483803523,
		3483803516,
		3483803512,
		3483803510,
		3483803503,
		3483803495,
		3483803494,
		3483803490,
		3483803487,
		3483803486,
		3483803479,
		3483803473,
		3483803467,
		3483803463
	},
	gameModeRewards = {
		Christmas2025 = {
			default = { maxReward = 300, chance = 0.3 },
			difficulty = {
				Easy = { maxReward = 300, chance = 0.3 },
				Hard = { maxReward = 600, chance = 0.3 }
			}
		},
		Survival = {
			default = { maxReward = 125, chance = 0.3 },
			difficulty = {
				Easy = { maxReward = 125, chance = 0.3 },
				Casual = { maxReward = 225, chance = 0.3 },
				Intermediate = { maxReward = 300, chance = 0.3 },
				Molten = { maxReward = 350, chance = 0.3 },
				Fallen = { maxReward = 525, chance = 0.3 },
				Frost = { maxReward = 650, chance = 0.3 },
				Trial = { maxReward = 700, chance = 0.3 }
			}
		},
		Hardcore = {
			default = { maxReward = 800, chance = 0.3 }
		},
		Special = {
			default = { maxReward = 500, chance = 0.3 },
			difficulty = {
				Badlands = { maxReward = 580, chance = 0.3 },
				PizzaParty = { maxReward = 600, chance = 0.3 },
				PollutedWasteland = { maxReward = 600, chance = 0.3 }
			}
		}
	},
	tiers = {
		{
			name = "Rank 1",
			icon = 5870325711,
			product = 3483803241,
			experience = 20,
			rewards = {
				{ type = "stat", stat = "Experience", amount = 200 },
				{ type = "stat", stat = "SpinTickets", amount = 4, premium = true }
			}
		},
		{
			name = "Rank 2",
			icon = 5870325711,
			product = 3483803250,
			experience = 55,
			rewards = {
				{ type = "stat", stat = "Coins", amount = 250 },
				{ type = "consumable", name = "Santa’s Air Strike", amount = 3, premium = true }
			}
		},
		{
			name = "Rank 3",
			icon = 5870325711,
			product = 3483803257,
			experience = 110,
			rewards = {
				{ type = "consumable", name = "Present Cluster Bomb", amount = 5 },
				{ type = "crate", name = "High Grade", amount = 3, premium = true }
			}
		},
		{
			name = "Rank 4",
			icon = 5870325711,
			product = 3483803261,
			experience = 190,
			rewards = {
				{ type = "stat", stat = "Experience", amount = 250 },
				{ type = "crate", name = "Premium", premium = true }
			}
		},
		{
			name = "Rank 5",
			icon = 5870325711,
			product = 3483803263,
			experience = 295,
			rewards = {
				{ type = "skin", tower = "Scout", skin = "Penguin" },
				{ type = "charm", name = "Seal", premium = true }
			}
		},
		{
			name = "Rank 6",
			icon = 5870325711,
			product = 3483803271,
			experience = 430,
			rewards = {
				{ type = "stat", stat = "Coins", amount = 300 },
				{ type = "consumable", name = "Fruit Cake", amount = 3, premium = true }
			}
		},
		{
			name = "Rank 7",
			icon = 5870325711,
			product = 3483803276,
			experience = 590,
			rewards = {
				{ type = "sticker", name = "Clapping Righty and Lefty" },
				{ type = "nametag", name = "Carols", premium = true }
			}
		},
		{
			name = "Rank 8",
			icon = 5870325711,
			product = 3483803281,
			experience = 780,
			rewards = {
				{ type = "stat", stat = "SpinTickets", amount = 2 },
				{ type = "consumable", name = "Holy Hand Grenade", amount = 1, premium = true }
			}
		},
		{
			name = "Rank 9",
			icon = 5870325711,
			product = 3483803285,
			experience = 1000,
			rewards = {
				{ type = "emote", name = "Bow" },
				{ type = "emote", name = "Nutcracker", premium = true }
			}
		},
		{
			name = "Rank 10",
			icon = 5870325711,
			product = 3483803290,
			experience = 1255,
			rewards = {
				{ type = "skin", tower = "Freezer", skin = "Polar Bear" },
				{ type = "skin", tower = "Assassin", skin = "Saber Tooth Tiger", premium = true }
			}
		},
		{
			name = "Rank 11",
			icon = 5870325711,
			product = 3483803297,
			experience = 1540,
			rewards = {
				{ type = "stat", stat = "Experience", amount = 300 },
				{ type = "nametag", name = "Winter Lights", premium = true }
			}
		},
		{
			name = "Rank 12",
			icon = 5870325711,
			product = 3483803305,
			experience = 1860,
			rewards = {
				{ type = "stat", stat = "Coins", amount = 350 },
				{ type = "stat", stat = "TimescaleTickets", amount = 4, premium = true }
			}
		},
		{
			name = "Rank 13",
			icon = 5870325711,
			product = 3483803312,
			experience = 2215,
			rewards = {
				{ type = "consumable", name = "Festive Tree", amount = 10 },
				{ type = "consumable", name = "Nuke", amount = 2, premium = true }
			}
		},
		{
			name = "Rank 14",
			icon = 5870325711,
			product = 3483803318,
			experience = 2605,
			rewards = {
				{ type = "nametag", name = "Snow Day" },
				{ type = "charm", name = "Grinch Turret", premium = true }
			}
		},
		{
			name = "Rank 15",
			icon = 5870325711,
			product = 3483803323,
			experience = 3030,
			rewards = {
				{ type = "skin", tower = "Trapper", skin = "Holiday" },
				{ type = "skin", tower = "Ace Pilot", skin = "Toy Plane", premium = true }
			}
		},
		{
			name = "Rank 16",
			icon = 5870325711,
			product = 3483803330,
			experience = 3490,
			rewards = {
				{ type = "stat", stat = "Experience", amount = 325 },
				{ type = "consumable", name = "Present Cluster Bomb", amount = 5, premium = true }
			}
		},
		{
			name = "Rank 17",
			icon = 5870325711,
			product = 3483803334,
			experience = 3990,
			rewards = {
				{ type = "stat", stat = "Coins", amount = 400 },
				{ type = "emote", name = "Ice Skating", premium = true }
			}
		},
		{
			name = "Rank 18",
			icon = 5870325711,
			product = 3483803338,
			experience = 4525,
			rewards = {
				{ type = "stat", stat = "SpinTickets", amount = 4 },
				{ type = "consumable", name = "Fruit Cake", amount = 6, premium = true }
			}
		},
		{
			name = "Rank 19",
			icon = 5870325711,
			product = 3483803344,
			experience = 5100,
			rewards = {
				{ type = "charm", name = "Rat King" },
				{ type = "sticker", name = "Reindeer Mech Yipee", premium = true }
			}
		},
		{
			name = "Rank 20",
			icon = 5870325711,
			product = 3483803350,
			experience = 5715,
			rewards = {
				{ type = "skin", tower = "Pyromancer", skin = "Reindeer" },
				{ type = "skin", tower = "Medic", skin = "Toy Ballerina", premium = true }
			}
		},
		{
			name = "Rank 21",
			icon = 5870325711,
			product = 3483803355,
			experience = 6370,
			rewards = {
				{ type = "stat", stat = "Experience", amount = 350 },
				{ type = "nametag", name = "Frozen Solid", premium = true }
			}
		},
		{
			name = "Rank 22",
			icon = 5870325711,
			product = 3483803361,
			experience = 7065,
			rewards = {
				{ type = "stat", stat = "Coins", amount = 500 },
				{ type = "stat", stat = "SpinTickets", amount = 4, premium = true }
			}
		},
		{
			name = "Rank 23",
			icon = 5870325711,
			product = 3483803368,
			experience = 7800,
			rewards = {
				{ type = "consumable", name = "Holy Hand Grenade", amount = 1 },
				{ type = "consumable", name = "Molten Monster", amount = 2, premium = true }
			}
		},
		{
			name = "Rank 24",
			icon = 5870325711,
			product = 3483803373,
			experience = 8575,
			rewards = {
				{ type = "emote", name = "Ballerina Spin" },
				{ type = "charm", name = "Creepy Santa", premium = true }
			}
		},
		{
			name = "Rank 25",
			icon = 5870325711,
			product = 3483803380,
			experience = 9395,
			rewards = {
				{ type = "skin", tower = "Ranger", skin = "Eskimo" },
				{ type = "skin", tower = "Crook Boss", skin = "Rat King", premium = true }
			}
		},
		{
			name = "Rank 26",
			icon = 5870325711,
			product = 3483803386,
			experience = 10255,
			rewards = {
				{ type = "stat", stat = "Experience", amount = 375 },
				{ type = "nametag", name = "Showstopper", premium = true }
			}
		},
		{
			name = "Rank 27",
			icon = 5870325711,
			product = 3483803388,
			experience = 11160,
			rewards = {
				{ type = "stat", stat = "Coins", amount = 650 },
				{ type = "stat", stat = "TimescaleTickets", amount = 4, premium = true }
			}
		},
		{
			name = "Rank 28",
			icon = 5870325711,
			product = 3483803393,
			experience = 12105,
			rewards = {
				{ type = "sticker", name = "Side Eye Polar Bear" },
				{ type = "emote", name = "Rocking Chair", premium = true }
			}
		},
		{
			name = "Rank 29",
			icon = 5870325711,
			product = 3483803399,
			experience = 13095,
			rewards = {
				{ type = "nametag", name = "Dark Frost" },
				{ type = "sticker", name = "Mischievous Grinchy", premium = true }
			}
		},
		{
			name = "Rank 30",
			icon = 5870325711,
			product = 3483803406,
			experience = 14130,
			rewards = {
				{ type = "skin", tower = "DJ Booth", skin = "Gingerbread" },
				{ type = "skin", tower = "Mortar", skin = "Krampus", premium = true }
			}
		},
		{
			name = "Rank 31",
			icon = 5870325711,
			product = 3483803414,
			experience = 15210,
			rewards = {
				{ type = "stat", stat = "Experience", amount = 400 },
				{ type = "crate", name = "Premium", premium = true }
			}
		},
		{
			name = "Rank 32",
			icon = 5870325711,
			product = 3483803423,
			experience = 16335,
			rewards = {
				{ type = "stat", stat = "Coins", amount = 800 },
				{ type = "nametag", name = "Giftbearer", premium = true }
			}
		},
		{
			name = "Rank 33",
			icon = 5870325711,
			product = 3483803426,
			experience = 17505,
			rewards = {
				{ type = "consumable", name = "Holy Hand Grenade", amount = 2 },
				{ type = "crate", name = "High Grade", amount = 3, premium = true }
			}
		},
		{
			name = "Rank 34",
			icon = 5870325711,
			product = 3483803431,
			experience = 18720,
			rewards = {
				{ type = "emote", name = "Old Man Candy Cane" },
				{ type = "charm", name = "Narrator", premium = true }
			}
		},
		{
			name = "Rank 35",
			icon = 5870325711,
			product = 3483803437,
			experience = 19985,
			rewards = {
				{ type = "skin", tower = "Necromancer", skin = "Creepy Santa" },
				{ type = "skin", tower = "Turret", skin = "Grinch", premium = true }
			}
		},
		{
			name = "Rank 36",
			icon = 5870325711,
			product = 3483803439,
			experience = 21295,
			rewards = {
				{ type = "stat", stat = "Experience", amount = 500 },
				{ type = "consumable", name = "Holy Hand Grenade", amount = 2, premium = true }
			}
		},
		{
			name = "Rank 37",
			icon = 5870325711,
			product = 3483803443,
			experience = 22650,
			rewards = {
				{ type = "stat", stat = "Coins", amount = 1000 },
				{ type = "stat", stat = "SpinTickets", amount = 5, premium = true }
			}
		},
		{
			name = "Rank 38",
			icon = 5870325711,
			product = 3483803450,
			experience = 24055,
			rewards = {
				{ type = "nametag", name = "Guiding Star" },
				{ type = "sticker", name = "Narrator Chill Guy", premium = true }
			}
		},
		{
			name = "Rank 39",
			icon = 5870325711,
			product = 3483803454,
			experience = 25505,
			rewards = {
				{ type = "charm", name = "Narrator" },
				{ type = "emote", name = "Winter Express", premium = true }
			}
		},
		{
			name = "Rank 40",
			icon = 5870325711,
			product = 3483803457,
			experience = 27005,
			rewards = {
				{ type = "skin", tower = "Commander", skin = "Wonderland" },
				{ type = "skin", tower = "Hacker", skin = "Reindeer Mech", premium = true }
			}
		}
	}
})