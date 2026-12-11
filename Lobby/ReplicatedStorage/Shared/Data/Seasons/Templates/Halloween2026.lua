local parent = script.Parent.Parent
local Types = require(parent.Types)
local Timezone = require(parent.Timezone)

return Types({
	name = "Solar Requiem",
	icon = 72381737426330,
	cover = 118233101577055,
	regularIcon = 104346146511498,
	home = 0,
	color = Color3.fromRGB(255, 34, 200),
	startsAt = Timezone("EST")(DateTime.fromUniversalTime(2026, 9, 1, 17, 0)),
	endsAt = Timezone("EST")(DateTime.fromUniversalTime(2026, 11, 20, 13, 0)),
	currency = { name = "Fragment", icon = 104346146511498 },
	battlepass = 3717348477,
	giftBattlepass = 3717348476,
	gameModeRewards = {
		Halloween2026 = {
			default = { maxReward = 100, chance = 0.1, waveExponent = 3 },
			difficulty = {
				Act1Easy = { maxReward = 75, chance = 0.1 },
				Act1 = { maxReward = 150, chance = 0.1 },
				Act2Easy = { maxReward = 100, chance = 0.1 },
				Act2 = { maxReward = 300, chance = 0.1 },
				Act3Easy = { maxReward = 150, chance = 0.1 },
				Act3 = { maxReward = 500, chance = 0.1 },
				Act4Easy = { maxReward = 350, chance = 0.1 },
				Act4 = { maxReward = 1000, chance = 0.1 }
			}
		},
		Survival = {
			default = { maxReward = 75, chance = 0.1, waveExponent = 3 },
			difficulty = {
				Easy = { maxReward = 75, chance = 0.1 },
				Casual = { maxReward = 150, chance = 0.1 },
				Intermediate = { maxReward = 275, chance = 0.1 },
				Molten = { maxReward = 375, chance = 0.1 },
				Fallen = { maxReward = 525, chance = 0.1 },
				Frost = { maxReward = 650, chance = 0.1 },
				Trial = { maxReward = 800, chance = 0.1 }
			}
		},
		Hardcore = {
			default = { maxReward = 900, chance = 0.1, waveExponent = 3.45 },
			difficulty = {
				Easy = { maxReward = 900, chance = 0.1 },
				Hard = { maxReward = 1800, chance = 0.1 }
			}
		},
		Special = {
			default = { maxReward = 500, chance = 0.1, waveExponent = 3 },
			difficulty = {
				Badlands = { maxReward = 500, chance = 0.1 },
				PizzaParty = { maxReward = 550, chance = 0.1 },
				PollutedWasteland = { maxReward = 750, chance = 0.1 }
			}
		}
	},
	skipAllProducts = {
		3717348752,
		3717348748,
		3717348745,
		3717348736,
		3717348734,
		3717348731,
		3717348728,
		3717348724,
		3717348721,
		3717348717,
		3717348714,
		3717348712,
		3717348709,
		3717348708,
		3717348706,
		3717348703,
		3717348702,
		3717348698,
		3717348695,
		3717348692,
		3717348687,
		3717348684,
		3717348682,
		3717348677,
		3717348672,
		3717348670,
		3717348668,
		3717348664,
		3717348660,
		3717348658,
		3717348655,
		3717348653,
		3717348647,
		3717348645,
		3717348640,
		3717348636,
		3717348632,
		3717348627,
		3717348624,
		3717348618
	},
	tiers = {
		{
			name = "Rank 1",
			icon = 5870325711,
			product = 3717348479,
			experience = 15,
			rewards = {
				{ type = "stat", stat = "Experience", amount = 200 },
				{ type = "stat", stat = "TimescaleTickets", amount = 3, premium = true }
			}
		},
		{
			name = "Rank 2",
			icon = 5870325711,
			product = 3717348484,
			experience = 45,
			rewards = {
				{ type = "stat", stat = "Coins", amount = 300 },
				{ type = "consumable", name = "Pumpkin Bomb", amount = 2, premium = true }
			}
		},
		{
			name = "Rank 3",
			icon = 5870325711,
			product = 3717348485,
			experience = 90,
			rewards = {
				{ type = "consumable", name = "Sugar Rush", amount = 2 },
				{ type = "crate", name = "High Grade", amount = 2, premium = true }
			}
		},
		{
			name = "Rank 4",
			icon = 5870325711,
			product = 3717348487,
			experience = 155,
			rewards = {
				{ type = "stat", stat = "Experience", amount = 300 },
				{ type = "nametag", name = "Comet", premium = true }
			}
		},
		{
			name = "Rank 5",
			icon = 5870325711,
			product = 3717348491,
			experience = 240,
			rewards = {
				{ type = "skin", tower = "Soldier", skin = "Eclipse" },
				{ type = "consumable", name = "Sugar Rush", amount = 3, premium = true }
			}
		},
		{
			name = "Rank 6",
			icon = 5870325711,
			product = 3717348495,
			experience = 350,
			rewards = {
				{ type = "stat", stat = "Coins", amount = 350 },
				{ type = "skin", tower = "Pyromancer", skin = "Demon", premium = true }
			}
		},
		{
			name = "Rank 7",
			icon = 5870325711,
			product = 3717348500,
			experience = 480,
			rewards = {
				{ type = "crate", name = "Mid Grade", amount = 1 },
				{ type = "stat", stat = "SpinTickets", amount = 3, premium = true }
			}
		},
		{
			name = "Rank 8",
			icon = 5870325711,
			product = 3717348501,
			experience = 635,
			rewards = {
				{ type = "stat", stat = "TimescaleTickets", amount = 2 },
				{ type = "consumable", name = "Nuke", amount = 1, premium = true }
			}
		},
		{
			name = "Rank 9",
			icon = 5870325711,
			product = 3717348504,
			experience = 815,
			rewards = {
				{ type = "emote", name = "Eclipse Viewing" },
				{ type = "nametag", name = "Space Debris", premium = true }
			}
		},
		{
			name = "Rank 10",
			icon = 5870325711,
			product = 3717348506,
			experience = 1020,
			rewards = {
				{ type = "skin", tower = "Boomerang", skin = "Moon" },
				{ type = "crate", name = "High Grade", amount = 2, premium = true }
			}
		},
		{
			name = "Rank 11",
			icon = 5870325711,
			product = 3717348511,
			experience = 1250,
			rewards = {
				{ type = "stat", stat = "Experience", amount = 400 },
				{ type = "emote", name = "Zero Gravity", premium = true }
			}
		},
		{
			name = "Rank 12",
			icon = 5870325711,
			product = 3717348515,
			experience = 1505,
			rewards = {
				{ type = "nametag", name = "Eclipse" },
				{ type = "skin", tower = "Crook Boss", skin = "Eclipse", premium = true }
			}
		},
		{
			name = "Rank 13",
			icon = 5870325711,
			product = 3717348517,
			experience = 1790,
			rewards = {
				{ type = "stat", stat = "Coins", amount = 400 },
				{ type = "sticker", name = "Penumbra Think", premium = true }
			}
		},
		{
			name = "Rank 14",
			icon = 5870325711,
			product = 3717348521,
			experience = 2105,
			rewards = {
				{ type = "sticker", name = "Lunar Servant Meditate" },
				{ type = "consumable", name = "Molten Monster", amount = 1, premium = true }
			}
		},
		{
			name = "Rank 15",
			icon = 5870325711,
			product = 3717348522,
			experience = 2445,
			rewards = {
				{ type = "consumable", name = "Pumpkin Bomb", amount = 2 },
				{ type = "charm", name = "Penumbras", premium = true }
			}
		},
		{
			name = "Rank 16",
			icon = 5870325711,
			product = 3717348526,
			experience = 2815,
			rewards = {
				{ type = "skin", tower = "Trapper", skin = "Clown" },
				{ type = "stat", stat = "SpinTickets", amount = 5, premium = true }
			}
		},
		{
			name = "Rank 17",
			icon = 5870325711,
			product = 3717348530,
			experience = 3215,
			rewards = {
				{ type = "stat", stat = "Coins", amount = 450 },
				{ type = "consumable", name = "Necromancer's Tome", amount = 2, premium = true }
			}
		},
		{
			name = "Rank 18",
			icon = 5870325711,
			product = 3717348536,
			experience = 3645,
			rewards = {
				{ type = "consumable", name = "Necromancer's Tome", amount = 2 },
				{ type = "skin", tower = "Engineer", skin = "Eclipse", premium = true }
			}
		},
		{
			name = "Rank 19",
			icon = 5870325711,
			product = 3717348539,
			experience = 4105,
			rewards = {
				{ type = "stat", stat = "Experience", amount = 500 },
				{ type = "emote", name = "Constellations", premium = true }
			}
		},
		{
			name = "Rank 20",
			icon = 5870325711,
			product = 3717348544,
			experience = 4600,
			rewards = {
				{ type = "charm", name = "Lunar Knight" },
				{ type = "crate", name = "High Grade", amount = 2, premium = true }
			}
		},
		{
			name = "Rank 21",
			icon = 5870325711,
			product = 3717348545,
			experience = 5125,
			rewards = {
				{ type = "consumable", name = "Turkey Leg", amount = 12 },
				{ type = "consumable", name = "Nuke", amount = 1, premium = true }
			}
		},
		{
			name = "Rank 22",
			icon = 5870325711,
			product = 3717348547,
			experience = 5680,
			rewards = {
				{ type = "skin", tower = "Assassin", skin = "Butcher" },
				{ type = "stat", stat = "TimescaleTickets", amount = 5, premium = true }
			}
		},
		{
			name = "Rank 23",
			icon = 5870325711,
			product = 3717348549,
			experience = 6270,
			rewards = {
				{ type = "stat", stat = "Coins", amount = 600 },
				{ type = "nametag", name = "Lunar Eclipse", premium = true }
			}
		},
		{
			name = "Rank 24",
			icon = 5870325711,
			product = 3717348554,
			experience = 6895,
			rewards = {
				{ type = "sticker", name = "Umbra" },
				{ type = "skin", tower = "EvolvedOperator", skin = "Sun", premium = true }
			}
		},
		{
			name = "Rank 25",
			icon = 5870325711,
			product = 3717348558,
			experience = 7550,
			rewards = {
				{ type = "nametag", name = "Super Nova" },
				{ type = "consumable", name = "Nuke", amount = 1, premium = true }
			}
		},
		{
			name = "Rank 26",
			icon = 5870325711,
			product = 3717348561,
			experience = 8240,
			rewards = {
				{ type = "crate", name = "Sun Moon", amount = 1 },
				{ type = "sticker", name = "MY EYES", premium = true }
			}
		},
		{
			name = "Rank 27",
			icon = 5870325711,
			product = 3717348566,
			experience = 8965,
			rewards = {
				{ type = "stat", stat = "Experience", amount = 700 },
				{ type = "nametag", name = "Solar", premium = true }
			}
		},
		{
			name = "Rank 28",
			icon = 5870325711,
			product = 3717348568,
			experience = 9725,
			rewards = {
				{ type = "skin", tower = "Cowboy", skin = "Eclipse" },
				{ type = "consumable", name = "Molten Monster", amount = 2, premium = true }
			}
		},
		{
			name = "Rank 29",
			icon = 5870325711,
			product = 3717348572,
			experience = 10520,
			rewards = {
				{ type = "stat", stat = "Coins", amount = 650 },
				{ type = "emote", name = "Sun Swing", premium = true }
			}
		},
		{
			name = "Rank 30",
			icon = 5870325711,
			product = 3717348577,
			experience = 11350,
			rewards = {
				{ type = "charm", name = "Solar Knight" },
				{ type = "skin", tower = "EvolvedJuggernaut", skin = "Eclipse", premium = true }
			}
		},
		{
			name = "Rank 31",
			icon = 5870325711,
			product = 3717348579,
			experience = 12215,
			rewards = {
				{ type = "consumable", name = "Pumpkin Bomb", amount = 3 },
				{ type = "crate", name = "High Grade", amount = 2, premium = true }
			}
		},
		{
			name = "Rank 32",
			icon = 5870325711,
			product = 3717348586,
			experience = 13115,
			rewards = {
				{ type = "sticker", name = "Calm" },
				{ type = "charm", name = "Solar Mortar", premium = true }
			}
		},
		{
			name = "Rank 33",
			icon = 5870325711,
			product = 3717348589,
			experience = 14050,
			rewards = {
				{ type = "stat", stat = "Experience", amount = 800 },
				{ type = "sticker", name = "Umbra Penumbra Bonk", premium = true }
			}
		},
		{
			name = "Rank 34",
			icon = 5870325711,
			product = 3717348592,
			experience = 15025,
			rewards = {
				{ type = "skin", tower = "Demoman", skin = "Celestial" },
				{ type = "consumable", name = "Pumpkin Bomb", amount = 4, premium = true }
			}
		},
		{
			name = "Rank 35",
			icon = 5870325711,
			product = 3717348597,
			experience = 16035,
			rewards = {
				{ type = "stat", stat = "TimescaleTickets", amount = 2 },
				{ type = "nametag", name = "Stardust", premium = true }
			}
		},
		{
			name = "Rank 36",
			icon = 5870325711,
			product = 3717348601,
			experience = 17085,
			rewards = {
				{ type = "emote", name = "Moonspell" },
				{ type = "skin", tower = "Necromancer", skin = "Lunar", premium = true }
			}
		},
		{
			name = "Rank 37",
			icon = 5870325711,
			product = 3717348604,
			experience = 18170,
			rewards = {
				{ type = "stat", stat = "Coins", amount = 750 },
				{ type = "crate", name = "Sun Moon", amount = 1, premium = true }
			}
		},
		{
			name = "Rank 38",
			icon = 5870325711,
			product = 3717348610,
			experience = 19295,
			rewards = {
				{ type = "charm", name = "Dispatcher" },
				{ type = "emote", name = "Pocket Eclipse", premium = true }
			}
		},
		{
			name = "Rank 39",
			icon = 5870325711,
			product = 3717348612,
			experience = 20455,
			rewards = {
				{ type = "crate", name = "High Grade", amount = 3 },
				{ type = "charm", name = "Umbra", premium = true }
			}
		},
		{
			name = "Rank 40",
			icon = 5870325711,
			product = 3717348615,
			experience = 21655,
			rewards = {
				{ type = "skin", tower = "Ace Pilot", skin = "Moon" },
				{ type = "skin", tower = "Mortar", skin = "Solar", premium = true }
			}
		}
	}
})