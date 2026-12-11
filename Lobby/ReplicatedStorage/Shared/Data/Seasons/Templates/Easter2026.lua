local parent = script.Parent.Parent
local Types = require(parent.Types)
local Timezone = require(parent.Timezone)

return Types({
	name = "Spring Frenzy",
	icon = 128763197703481,
	cover = 117973524778394,
	regularIcon = 86790225450686,
	home = 0,
	color = Color3.fromRGB(60, 188, 220),
	startsAt = Timezone("EST")(DateTime.fromUniversalTime(2026, 3, 16)),
	endsAt = Timezone("EST")(DateTime.fromUniversalTime(2026, 6, 11)),
	currency = { name = "Bunz", icon = 86790225450686 },
	battlepass = 3569336084,
	giftBattlepass = 3569336079,
	gameModeRewards = {
		DuckEvent = {
			default = { maxReward = 500, chance = 0.1 },
			difficulty = {
				Hard = { maxReward = 575, chance = 0.3 },
				Easy = { maxReward = 250, chance = 0.3 }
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
	skipAllProducts = {
		3569338103,
		3569338097,
		3569338095,
		3569338091,
		3569338085,
		3569338081,
		3569338078,
		3569338074,
		3569338069,
		3569338061,
		3569338056,
		3569338051,
		3569338046,
		3569338041,
		3569338036,
		3569338032,
		3569338027,
		3569338023,
		3569338013,
		3569338009,
		3569338003,
		3569337995,
		3569337993,
		3569337989,
		3569337983,
		3569337978,
		3569337973,
		3569337969,
		3569337962,
		3569337956,
		3569337951,
		3569337946,
		3569337941,
		3569337935,
		3569337929,
		3569337923,
		3569337921,
		3569337915,
		3569337906,
		3569337902
	},
	tiers = {
		{
			name = "Rank 1",
			icon = 5870325711,
			product = 3569336087,
			experience = 30,
			rewards = {
				{ type = "stat", stat = "Experience", amount = 200 },
				{ type = "stat", stat = "SpinTickets", amount = 4, premium = true }
			}
		},
		{
			name = "Rank 2",
			icon = 5870325711,
			product = 3569336093,
			experience = 80,
			rewards = {
				{ type = "stat", stat = "Coins", amount = 250 },
				{ type = "consumable", name = "Ducky Squad", amount = 3, premium = true }
			}
		},
		{
			name = "Rank 3",
			icon = 5870325711,
			product = 3569337701,
			experience = 150,
			rewards = {
				{ type = "consumable", name = "Easter Egg", amount = 5 },
				{ type = "crate", name = "High Grade", amount = 3, premium = true }
			}
		},
		{
			name = "Rank 4",
			icon = 5870325711,
			product = 3569337710,
			experience = 250,
			rewards = {
				{ type = "stat", stat = "Experience", amount = 250 },
				{ type = "crate", name = "Premium", amount = 1, premium = true }
			}
		},
		{
			name = "Rank 5",
			icon = 5870325711,
			product = 3569337715,
			experience = 370,
			rewards = {
				{ type = "emote", name = "Petal Throw" },
				{ type = "sticker", name = "Dead Stare", premium = true }
			}
		},
		{
			name = "Rank 6",
			icon = 5870325711,
			product = 3569337720,
			experience = 520,
			rewards = {
				{ type = "stat", stat = "Coins", amount = 300 },
				{ type = "charm", name = "Easter Assassin", premium = true }
			}
		},
		{
			name = "Rank 7",
			icon = 5870325711,
			product = 3569337725,
			experience = 700,
			rewards = {
				{ type = "skin", tower = "Demoman", skin = "Egg" },
				{ type = "emote", name = "Ducklings", premium = true }
			}
		},
		{
			name = "Rank 8",
			icon = 5870325711,
			product = 3569337727,
			experience = 910,
			rewards = {
				{ type = "stat", stat = "SpinTickets", amount = 2 },
				{ type = "skin", tower = "Accelerator", skin = "Bunny", premium = true }
			}
		},
		{
			name = "Rank 9",
			icon = 5870325711,
			product = 3569337733,
			experience = 1150,
			rewards = {
				{ type = "sticker", name = "Shrug Scout" },
				{ type = "nametag", name = "LiveLaugh", premium = true }
			}
		},
		{
			name = "Rank 10",
			icon = 5870325711,
			product = 3569337734,
			experience = 1430,
			rewards = {
				{ type = "nametag", name = "Lemons" },
				{ type = "consumable", name = "Molten Monster", amount = 1, premium = true }
			}
		},
		{
			name = "Rank 11",
			icon = 5870325711,
			product = 3569337742,
			experience = 1740,
			rewards = {
				{ type = "stat", stat = "Experience", amount = 300 },
				{ type = "consumable", name = "Nuke", amount = 1, premium = true }
			}
		},
		{
			name = "Rank 12",
			icon = 5870325711,
			product = 3569337747,
			experience = 2080,
			rewards = {
				{ type = "stat", stat = "Coins", amount = 350 },
				{ type = "stat", stat = "TimescaleTickets", amount = 4, premium = true }
			}
		},
		{
			name = "Rank 13",
			icon = 5870325711,
			product = 3569337753,
			experience = 2460,
			rewards = {
				{ type = "consumable", name = "Easter Egg", amount = 10 },
				{ type = "charm", name = "Easter Snapper", premium = true }
			}
		},
		{
			name = "Rank 14",
			icon = 5870325711,
			product = 3569337755,
			experience = 2870,
			rewards = {
				{ type = "skin", tower = "Minigunner", skin = "Easter" },
				{ type = "sticker", name = "WOW", premium = true }
			}
		},
		{
			name = "Rank 15",
			icon = 5870325711,
			product = 3569337762,
			experience = 3320,
			rewards = {
				{ type = "charm", name = "Easter Egg" },
				{ type = "skin", tower = "Warden", skin = "Bunny", premium = true }
			}
		},
		{
			name = "Rank 16",
			icon = 5870325711,
			product = 3569337766,
			experience = 3800,
			rewards = {
				{ type = "stat", stat = "Experience", amount = 325 },
				{ type = "emote", name = "Bunny Hop", premium = true }
			}
		},
		{
			name = "Rank 17",
			icon = 5870325711,
			product = 3569337770,
			experience = 4320,
			rewards = {
				{ type = "stat", stat = "Coins", amount = 400 },
				{ type = "nametag", name = "Carrots", premium = true }
			}
		},
		{
			name = "Rank 18",
			icon = 5870325711,
			product = 3569337775,
			experience = 4870,
			rewards = {
				{ type = "stat", stat = "SpinTickets", amount = 4 },
				{ type = "consumable", name = "Holy Hand Grenade", amount = 2, premium = true }
			}
		},
		{
			name = "Rank 19",
			icon = 5870325711,
			product = 3569337779,
			experience = 5460,
			rewards = {
				{ type = "emote", name = "Achoo" },
				{ type = "consumable", name = "Ducky Squad", amount = 3, premium = true }
			}
		},
		{
			name = "Rank 20",
			icon = 5870325711,
			product = 3569337782,
			experience = 6090,
			rewards = {
				{ type = "skin", tower = "Turret", skin = "Bunny" },
				{ type = "consumable", name = "Nuke", amount = 2, premium = true }
			}
		},
		{
			name = "Rank 21",
			icon = 5870325711,
			product = 3569337785,
			experience = 6760,
			rewards = {
				{ type = "stat", stat = "Experience", amount = 350 },
				{ type = "stat", stat = "SpinTickets", amount = 4, premium = true }
			}
		},
		{
			name = "Rank 22",
			icon = 5870325711,
			product = 3569337792,
			experience = 6760,
			rewards = {
				{ type = "stat", stat = "Coins", amount = 500 },
				{ type = "skin", tower = "Brawler", skin = "Bunny", premium = true }
			}
		},
		{
			name = "Rank 23",
			icon = 5870325711,
			product = 3569337795,
			experience = 8210,
			rewards = {
				{ type = "nametag", name = "Chicken" },
				{ type = "consumable", name = "Molten Monster", amount = 2, premium = true }
			}
		},
		{
			name = "Rank 24",
			icon = 5870325711,
			product = 3569337802,
			experience = 8990,
			rewards = {
				{ type = "sticker", name = "Silly" },
				{ type = "nametag", name = "EggHunt", premium = true }
			}
		},
		{
			name = "Rank 25",
			icon = 5870325711,
			product = 3569337806,
			experience = 9810,
			rewards = {
				{ type = "skin", tower = "Farm", skin = "Bunny" },
				{ type = "sticker", name = "Lock In", premium = true }
			}
		},
		{
			name = "Rank 26",
			icon = 5870325711,
			product = 3569337809,
			experience = 10670,
			rewards = {
				{ type = "stat", stat = "Experience", amount = 375 },
				{ type = "emote", name = "Coin Ride", premium = true }
			}
		},
		{
			name = "Rank 27",
			icon = 5870325711,
			product = 3569337816,
			experience = 11570,
			rewards = {
				{ type = "stat", stat = "Coins", amount = 650 },
				{ type = "stat", stat = "TimescaleTickets", amount = 4, premium = true }
			}
		},
		{
			name = "Rank 28",
			icon = 5870325711,
			product = 3569337821,
			experience = 12510,
			rewards = {
				{ type = "consumable", name = "Ducky Squad", amount = 6 },
				{ type = "skin", tower = "Shotgunner", skin = "SciBunny", premium = true }
			}
		},
		{
			name = "Rank 29",
			icon = 5870325711,
			product = 3569337829,
			experience = 13490,
			rewards = {
				{ type = "nametag", name = "Mushrooms" },
				{ type = "charm", name = "Easter Engineer", premium = true }
			}
		},
		{
			name = "Rank 30",
			icon = 5870325711,
			product = 3569337836,
			experience = 14510,
			rewards = {
				{ type = "skin", tower = "Freezer", skin = "Bunny" },
				{ type = "nametag", name = "Bees", premium = true }
			}
		},
		{
			name = "Rank 31",
			icon = 5870325711,
			product = 3569337841,
			experience = 15580,
			rewards = {
				{ type = "stat", stat = "Experience", amount = 400 },
				{ type = "consumable", name = "Nuke", amount = 2, premium = true }
			}
		},
		{
			name = "Rank 32",
			icon = 5870325711,
			product = 3569337845,
			experience = 16690,
			rewards = {
				{ type = "stat", stat = "Coins", amount = 800 },
				{ type = "crate", name = "High Grade", amount = 3, premium = true }
			}
		},
		{
			name = "Rank 33",
			icon = 5870325711,
			product = 3569337850,
			experience = 17840,
			rewards = {
				{ type = "consumable", name = "Molten Monster", amount = 2 },
				{ type = "crate", name = "Premium", premium = true }
			}
		},
		{
			name = "Rank 34",
			icon = 5870325711,
			product = 3569337855,
			experience = 19030,
			rewards = {
				{ type = "emote", name = "Fat Bunny" },
				{ type = "skin", tower = "Electroshocker", skin = "Easter", premium = true }
			}
		},
		{
			name = "Rank 35",
			icon = 5870325711,
			product = 3569337864,
			experience = 20260,
			rewards = {
				{ type = "skin", tower = "Assassin", skin = "SciBunny" },
				{ type = "sticker", name = "Not The Same", premium = true }
			}
		},
		{
			name = "Rank 36",
			icon = 5870325711,
			product = 3569337869,
			experience = 21540,
			rewards = {
				{ type = "stat", stat = "Experience", amount = 500 },
				{ type = "charm", name = "Easter Bunny", premium = true }
			}
		},
		{
			name = "Rank 37",
			icon = 5870325711,
			product = 3569337876,
			experience = 22860,
			rewards = {
				{ type = "stat", stat = "Coins", amount = 1000 },
				{ type = "emote", name = "Egg Launcher", premium = true }
			}
		},
		{
			name = "Rank 38",
			icon = 5870325711,
			product = 3569337885,
			experience = 24220,
			rewards = {
				{ type = "charm", name = "Big Gubby" },
				{ type = "nametag", name = "SpringRain", premium = true }
			}
		},
		{
			name = "Rank 39",
			icon = 5870325711,
			product = 3569337890,
			experience = 25630,
			rewards = {
				{ type = "crate", name = "Premium" },
				{ type = "consumable", name = "Holy Hand Grenade", amount = 2, premium = true }
			}
		},
		{
			name = "Rank 40",
			icon = 5870325711,
			product = 3569337898,
			experience = 27080,
			rewards = {
				{ type = "skin", tower = "Tesla", skin = "Garden" },
				{ type = "skin", tower = "Engineer", skin = "Bunny", premium = true }
			}
		}
	}
})