local parent = script.Parent.Parent
local Types = require(parent.Types)
local Timezone = require(parent.Timezone)

return Types({
	name = "Surf & Turf",
	icon = 136424390239530,
	cover = 137842400672890,
	home = 136424390239530,
	color = Color3.fromRGB(60, 188, 220),
	startsAt = Timezone("EST")(DateTime.fromUniversalTime(2025, 7, 1)),
	endsAt = Timezone("EST")(DateTime.fromUniversalTime(2025, 9, 3)),
	currency = { name = "BeachBall", icon = 136424390239530 },
	battlepass = 3327313201,
	giftBattlepass = 3327313188,
	gameModeRewards = {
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
		3327313793,
		3327313783,
		3327313775,
		3327313773,
		3327313766,
		3327313762,
		3327313751,
		3327313742,
		3327313737,
		3327313733,
		3327313728,
		3327313720,
		3327313712,
		3327313701,
		3327313686,
		3327313680,
		3327313671,
		3327313664,
		3327313659,
		3327313651,
		3327313643,
		3327313635,
		3327313627,
		3327313621,
		3327313611,
		3327313606,
		3327313600,
		3327313594,
		3327313590,
		3327313582,
		3327313575,
		3327313567,
		3327313561,
		3327313551,
		3327313547,
		3327313538,
		3327313530,
		3327313524,
		3327313513,
		3327313504
	},
	tiers = {
		{
			name = "Rank 1",
			icon = 5870325711,
			product = 3327313209,
			experience = 30,
			rewards = {
				{ type = "stat", stat = "TimescaleTickets", amount = 4, premium = true },
				{ type = "stat", stat = "Experience", amount = 200 }
			}
		},
		{
			name = "Rank 2",
			icon = 5870325711,
			product = 3327313218,
			experience = 80,
			rewards = {
				{ type = "consumable", name = "Heatwave", amount = 3, premium = true },
				{ type = "stat", stat = "Coins", amount = 250 }
			}
		},
		{
			name = "Rank 3",
			icon = 5870325711,
			product = 3327313225,
			experience = 150,
			rewards = {
				{ type = "crate", name = "High Grade", amount = 3, premium = true },
				{ type = "consumable", name = "Sandcastle", amount = 5 }
			}
		},
		{
			name = "Rank 4",
			icon = 5870325711,
			product = 3327313234,
			experience = 250,
			rewards = {
				{ type = "stat", stat = "Experience", amount = 250 },
				{ type = "crate", name = "Premium", amount = 1, premium = true }
			}
		},
		{
			name = "Rank 5",
			icon = 5870325711,
			product = 3327313242,
			experience = 370,
			rewards = {
				{ type = "skin", tower = "Scout", skin = "Shark" },
				{ type = "sticker", name = "Cool Shades Engineer", premium = true }
			}
		},
		{
			name = "Rank 6",
			icon = 5870325711,
			product = 3327313251,
			experience = 520,
			rewards = {
				{ type = "charm", name = "Commander Aquaman", premium = true },
				{ type = "stat", stat = "Coins", amount = 300 }
			}
		},
		{
			name = "Rank 7",
			icon = 5870325711,
			product = 3327313257,
			experience = 700,
			rewards = {
				{ type = "nametag", name = "SandCastle", premium = true },
				{ type = "sticker", name = "CHOMP" }
			}
		},
		{
			name = "Rank 8",
			icon = 5870325711,
			product = 3327313264,
			experience = 910,
			rewards = {
				{ type = "consumable", name = "Molten Monster", amount = 1, premium = true },
				{ type = "stat", stat = "SpinTickets", amount = 2 }
			}
		},
		{
			name = "Rank 9",
			icon = 5870325711,
			product = 3327313267,
			experience = 1150,
			rewards = {
				{ type = "emote", name = "Fish Spin" },
				{ type = "emote", name = "Sun Bathing", premium = true }
			}
		},
		{
			name = "Rank 10",
			icon = 5870325711,
			product = 3327313273,
			experience = 1430,
			rewards = {
				{ type = "skin", tower = "Sniper", skin = "Shrimp" },
				{ type = "skin", tower = "Militant", skin = "Acheron", premium = true }
			}
		},
		{
			name = "Rank 11",
			icon = 5870325711,
			product = 3327313276,
			experience = 1740,
			rewards = {
				{ type = "nametag", name = "Crab", premium = true },
				{ type = "stat", stat = "Experience", amount = 300 }
			}
		},
		{
			name = "Rank 12",
			icon = 5870325711,
			product = 3327313287,
			experience = 2080,
			rewards = {
				{ type = "stat", stat = "TimescaleTickets", amount = 4, premium = true },
				{ type = "stat", stat = "Coins", amount = 350 }
			}
		},
		{
			name = "Rank 13",
			icon = 5870325711,
			product = 3327313300,
			experience = 2460,
			rewards = {
				{ type = "consumable", name = "Nuke", amount = 2, premium = true },
				{ type = "consumable", name = "Sandcastle", amount = 10 }
			}
		},
		{
			name = "Rank 14",
			icon = 5870325711,
			product = 3327313315,
			experience = 2870,
			rewards = {
				{ type = "charm", name = "Brawler Lobster", premium = true },
				{ type = "nametag", name = "Beach" }
			}
		},
		{
			name = "Rank 15",
			icon = 5870325711,
			product = 3327313324,
			experience = 3320,
			rewards = {
				{ type = "skin", tower = "Freezer", skin = "Vendor", premium = true },
				{ type = "skin", tower = "Pyromancer", skin = "Pool Party" }
			}
		},
		{
			name = "Rank 16",
			icon = 5870325711,
			product = 3327313333,
			experience = 3800,
			rewards = {
				{ type = "consumable", name = "Heatwave", amount = 3, premium = true },
				{ type = "stat", stat = "Experience", amount = 325 }
			}
		},
		{
			name = "Rank 17",
			icon = 5870325711,
			product = 3327313341,
			experience = 4320,
			rewards = {
				{ type = "emote", name = "Crab Rave", premium = true },
				{ type = "stat", stat = "Coins", amount = 400 }
			}
		},
		{
			name = "Rank 18",
			icon = 5870325711,
			product = 3327313348,
			experience = 4870,
			rewards = {
				{ type = "consumable", name = "Molten Monster", amount = 2, premium = true },
				{ type = "stat", stat = "SpinTickets", amount = 4 }
			}
		},
		{
			name = "Rank 19",
			icon = 5870325711,
			product = 3327313357,
			experience = 5460,
			rewards = {
				{ type = "sticker", name = "Shrimp Fried Rice", premium = true },
				{ type = "charm", name = "Sniper Shrimp" }
			}
		},
		{
			name = "Rank 20",
			icon = 5870325711,
			product = 3327313363,
			experience = 6090,
			rewards = {
				{ type = "skin", tower = "Farm", skin = "Crab", premium = true },
				{ type = "skin", tower = "Trapper", skin = "Hermit" }
			}
		},
		{
			name = "Rank 21",
			icon = 5870325711,
			product = 3327313368,
			experience = 6760,
			rewards = {
				{ type = "nametag", name = "Tropical", premium = true },
				{ type = "stat", stat = "Experience", amount = 350 }
			}
		},
		{
			name = "Rank 22",
			icon = 5870325711,
			product = 3327313376,
			experience = 6760,
			rewards = {
				{ type = "stat", stat = "SpinTickets", amount = 4, premium = true },
				{ type = "stat", stat = "Coins", amount = 500 }
			}
		},
		{
			name = "Rank 23",
			icon = 5870325711,
			product = 3327313379,
			experience = 8210,
			rewards = {
				{ type = "consumable", name = "Molten Monster", amount = 2, premium = true },
				{ type = "sticker", name = "BBQ Pyromancer" }
			}
		},
		{
			name = "Rank 24",
			icon = 5870325711,
			product = 3327313382,
			experience = 8990,
			rewards = {
				{ type = "charm", name = "Electroshocker Jellyfish", premium = true },
				{ type = "emote", name = "Sandcastle" }
			}
		},
		{
			name = "Rank 25",
			icon = 5870325711,
			product = 3327313390,
			experience = 9810,
			rewards = {
				{ type = "skin", tower = "Brawler", skin = "Lobster", premium = true },
				{ type = "skin", tower = "Warden", skin = "Shark" }
			}
		},
		{
			name = "Rank 26",
			icon = 5870325711,
			product = 3327313394,
			experience = 10670,
			rewards = {
				{ type = "nametag", name = "MeltingIceCream", premium = true },
				{ type = "stat", stat = "Experience", amount = 375 }
			}
		},
		{
			name = "Rank 27",
			icon = 5870325711,
			product = 3327313401,
			experience = 11570,
			rewards = {
				{ type = "stat", stat = "TimescaleTickets", amount = 4, premium = true },
				{ type = "stat", stat = "Coins", amount = 650 }
			}
		},
		{
			name = "Rank 28",
			icon = 5870325711,
			product = 3327313410,
			experience = 12510,
			rewards = {
				{ type = "emote", name = "Flipping Burgers", premium = true },
				{ type = "consumable", name = "Heatwave", amount = 6 }
			}
		},
		{
			name = "Rank 29",
			icon = 5870325711,
			product = 3327313420,
			experience = 13490,
			rewards = {
				{ type = "sticker", name = "Aquaman", premium = true },
				{ type = "nametag", name = "Shrimp" }
			}
		},
		{
			name = "Rank 30",
			icon = 5870325711,
			product = 3327313426,
			experience = 14510,
			rewards = {
				{ type = "skin", tower = "Engineer", skin = "Beach", premium = true },
				{ type = "skin", tower = "Commander", skin = "Aqua" }
			}
		},
		{
			name = "Rank 31",
			icon = 5870325711,
			product = 3327313430,
			experience = 15580,
			rewards = {
				{ type = "crate", name = "Premium", premium = true },
				{ type = "stat", stat = "Experience", amount = 400 }
			}
		},
		{
			name = "Rank 32",
			icon = 5870325711,
			product = 3327313438,
			experience = 16690,
			rewards = {
				{ type = "nametag", name = "DeepSea", premium = true },
				{ type = "stat", stat = "Coins", amount = 800 }
			}
		},
		{
			name = "Rank 33",
			icon = 5870325711,
			product = 3327313446,
			experience = 17840,
			rewards = {
				{ type = "crate", name = "High Grade", amount = 3, premium = true },
				{ type = "consumable", name = "Molten Monster", amount = 2 }
			}
		},
		{
			name = "Rank 34",
			icon = 5870325711,
			product = 3327313455,
			experience = 19030,
			rewards = {
				{ type = "charm", name = "Accelerator Octopus", premium = true },
				{ type = "emote", name = "Sea Turtle" }
			}
		},
		{
			name = "Rank 35",
			icon = 5870325711,
			product = 3327313462,
			experience = 20260,
			rewards = {
				{ type = "skin", tower = "DJ Booth", skin = "Seal", premium = true },
				{ type = "skin", tower = "Ranger", skin = "Shark" }
			}
		},
		{
			name = "Rank 36",
			icon = 5870325711,
			product = 3327313471,
			experience = 21540,
			rewards = {
				{ type = "consumable", name = "Molten Monster", amount = 2, premium = true },
				{ type = "stat", stat = "Experience", amount = 500 }
			}
		},
		{
			name = "Rank 37",
			icon = 5870325711,
			product = 3327313476,
			experience = 22860,
			rewards = {
				{ type = "stat", stat = "SpinTickets", amount = 5, premium = true },
				{ type = "stat", stat = "Coins", amount = 1000 }
			}
		},
		{
			name = "Rank 38",
			icon = 5870325711,
			product = 3327313481,
			experience = 24220,
			rewards = {
				{ type = "sticker", name = "Sad Seal", premium = true },
				{ type = "nametag", name = "Heatwave" }
			}
		},
		{
			name = "Rank 39",
			icon = 5870325711,
			product = 3327313488,
			experience = 25630,
			rewards = {
				{ type = "emote", name = "Beach Ball", premium = true },
				{ type = "charm", name = "Trapper Hermit Crab" }
			}
		},
		{
			name = "Rank 40",
			icon = 5870325711,
			product = 3327313496,
			experience = 27080,
			rewards = {
				{ type = "skin", tower = "Accelerator", skin = "Octopus", premium = true },
				{ type = "skin", tower = "Electroshocker", skin = "Jellyfish" }
			}
		}
	}
})