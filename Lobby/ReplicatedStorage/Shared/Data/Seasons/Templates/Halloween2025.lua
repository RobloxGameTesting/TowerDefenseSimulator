local parent = script.Parent.Parent
local Types = require(parent.Types)
local Timezone = require(parent.Timezone)

return Types({
	name = "Null & Void",
	icon = 103511254538257,
	cover = 103511254538257,
	home = 0,
	color = Color3.fromRGB(220, 60, 60),
	startsAt = Timezone("EST")(DateTime.fromUniversalTime(2024, 10, 1)),
	endsAt = Timezone("EST")(DateTime.fromUniversalTime(2025, 12, 1, 19, 0, 0)),
	currency = { name = "Gumdrop", icon = 109967561334777 },
	battlepass = 3434321093,
	giftBattlepass = 3434321086,
	skipAllProducts = {
		3434321807,
		3434321801,
		3434321789,
		3434321782,
		3434321771,
		3434321766,
		3434321757,
		3434321751,
		3434321743,
		3434321734,
		3434321723,
		3434321710,
		3434321698,
		3434321690,
		3434321682,
		3434321673,
		3434321662,
		3434321658,
		3434321648,
		3434321637,
		3434321626,
		3434321623,
		3434321615,
		3434321603,
		3434321591,
		3434321583,
		3434321572,
		3434321566,
		3434321560,
		3434321550,
		3434321543,
		3434321537,
		3434321530,
		3434321525,
		3434321516,
		3434321504,
		3434321500,
		3434321492,
		3434321482,
		3434321477
	},
	gameModeRewards = {
		Halloween2025 = {
			default = { maxReward = 300, chance = 0.3 },
			difficulty = {
				Act1Easy = { maxReward = 175, chance = 0.3 },
				Act1 = { maxReward = 375, chance = 0.3 },
				Act2Easy = { maxReward = 300, chance = 0.3 },
				Act2 = { maxReward = 600, chance = 0.3 },
				Act3Easy = { maxReward = 400, chance = 0.3 },
				Act3 = { maxReward = 800, chance = 0.1 }
			}
		},
		Survival = {
			default = { maxReward = 40, chance = 0.3 },
			difficulty = {
				Easy = { maxReward = 125, chance = 0.3 },
				Casual = { maxReward = 225, chance = 0.3 },
				Intermediate = { maxReward = 300, chance = 0.3 },
				Molten = { maxReward = 350, chance = 0.3 },
				Fallen = { maxReward = 525, chance = 0.3 },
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
			product = 3434321098,
			experience = 15,
			rewards = {
				{ type = "stat", stat = "Experience", amount = 200 },
				{ type = "stat", stat = "SpinTickets", amount = 4, premium = true }
			}
		},
		{
			name = "Rank 2",
			icon = 5870325711,
			product = 3434321109,
			experience = 45,
			rewards = {
				{ type = "stat", stat = "Coins", amount = 250 },
				{ type = "consumable", name = "Necromancer's Tome", amount = 3, premium = true }
			}
		},
		{
			name = "Rank 3",
			icon = 5870325711,
			product = 3434321118,
			experience = 90,
			rewards = {
				{ type = "consumable", name = "Unholy Storm", amount = 5 },
				{ type = "crate", name = "High Grade", amount = 3, premium = true }
			}
		},
		{
			name = "Rank 4",
			icon = 5870325711,
			product = 3434321130,
			experience = 155,
			rewards = {
				{ type = "stat", stat = "Experience", amount = 250 },
				{ type = "crate", name = "Premium", premium = true }
			}
		},
		{
			name = "Rank 5",
			icon = 5870325711,
			product = 3434321142,
			experience = 240,
			rewards = {
				{ type = "skin", tower = "Demoman", skin = "Ghost" },
				{ type = "skin", tower = "Shotgunner", skin = "Null", premium = true }
			}
		},
		{
			name = "Rank 6",
			icon = 5870325711,
			product = 3434321152,
			experience = 350,
			rewards = {
				{ type = "stat", stat = "Coins", amount = 300 },
				{ type = "charm", name = "Null Necromancer", premium = true }
			}
		},
		{
			name = "Rank 7",
			icon = 5870325711,
			product = 3434321161,
			experience = 480,
			rewards = {
				{ type = "sticker", name = "Worried Scout" },
				{ type = "nametag", name = "GreenSlime", premium = true }
			}
		},
		{
			name = "Rank 8",
			icon = 5870325711,
			product = 3434321170,
			experience = 635,
			rewards = {
				{ type = "stat", stat = "SpinTickets", amount = 2 },
				{ type = "consumable", name = "Molten Monster", amount = 1, premium = true }
			}
		},
		{
			name = "Rank 9",
			icon = 5870325711,
			product = 3434321182,
			experience = 815,
			rewards = {
				{ type = "emote", name = "Dracula Dance" },
				{ type = "emote", name = "Living Statue", premium = true }
			}
		},
		{
			name = "Rank 10",
			icon = 5870325711,
			product = 3434321188,
			experience = 1020,
			rewards = {
				{ type = "skin", tower = "Soldier", skin = "Null" },
				{ type = "skin", tower = "Medic", skin = "Plague", premium = true }
			}
		},
		{
			name = "Rank 11",
			icon = 5870325711,
			product = 3434321196,
			experience = 1250,
			rewards = {
				{ type = "stat", stat = "Experience", amount = 300 },
				{ type = "nametag", name = "Spirits", premium = true }
			}
		},
		{
			name = "Rank 12",
			icon = 5870325711,
			product = 3434321206,
			experience = 1505,
			rewards = {
				{ type = "stat", stat = "Coins", amount = 350 },
				{ type = "stat", stat = "TimescaleTickets", amount = 4, premium = true }
			}
		},
		{
			name = "Rank 13",
			icon = 5870325711,
			product = 3434321217,
			experience = 1790,
			rewards = {
				{ type = "emote", name = "Headless" },
				{ type = "consumable", name = "Nuke", amount = 2, premium = true }
			}
		},
		{
			name = "Rank 14",
			icon = 5870325711,
			product = 3434321225,
			experience = 2105,
			rewards = {
				{ type = "nametag", name = "Blood Moon" },
				{ type = "charm", name = "Null Engineer", premium = true }
			}
		},
		{
			name = "Rank 15",
			icon = 5870325711,
			product = 3434321234,
			experience = 2445,
			rewards = {
				{ type = "skin", tower = "Militant", skin = "Undead" },
				{ type = "skin", tower = "Pyromancer", skin = "Hallow Punk", premium = true }
			}
		},
		{
			name = "Rank 16",
			icon = 5870325711,
			product = 3434321245,
			experience = 2815,
			rewards = {
				{ type = "stat", stat = "Experience", amount = 325 },
				{ type = "consumable", name = "Unholy Storm", amount = 5, premium = true }
			}
		},
		{
			name = "Rank 17",
			icon = 5870325711,
			product = 3434321250,
			experience = 3215,
			rewards = {
				{ type = "stat", stat = "Coins", amount = 400 },
				{ type = "emote", name = "Rifted Away", premium = true }
			}
		},
		{
			name = "Rank 18",
			icon = 5870325711,
			product = 3434321262,
			experience = 3645,
			rewards = {
				{ type = "stat", stat = "SpinTickets", amount = 4 },
				{ type = "consumable", name = "Necromancer's Tome", amount = 6, premium = true }
			}
		},
		{
			name = "Rank 19",
			icon = 5870325711,
			product = 3434321270,
			experience = 4105,
			rewards = {
				{ type = "charm", name = "Null Scout" },
				{ type = "sticker", name = "Job Application", premium = true }
			}
		},
		{
			name = "Rank 20",
			icon = 5870325711,
			product = 3434321281,
			experience = 4600,
			rewards = {
				{ type = "skin", tower = "Rocketeer", skin = "Ghost" },
				{ type = "skin", tower = "Cowboy", skin = "Vampire Hunter", premium = true }
			}
		},
		{
			name = "Rank 21",
			icon = 5870325711,
			product = 3434321286,
			experience = 5125,
			rewards = {
				{ type = "stat", stat = "Experience", amount = 350 },
				{ type = "stat", stat = "Coins", amount = 500, premium = true }
			}
		},
		{
			name = "Rank 22",
			icon = 5870325711,
			product = 3434321293,
			experience = 5680,
			rewards = {
				{ type = "stat", stat = "Coins", amount = 500 },
				{ type = "stat", stat = "SpinTickets", amount = 4, premium = true }
			}
		},
		{
			name = "Rank 23",
			icon = 5870325711,
			product = 3434321300,
			experience = 6270,
			rewards = {
				{ type = "sticker", name = "Werewolf Commander" },
				{ type = "consumable", name = "Nuke", amount = 2, premium = true }
			}
		},
		{
			name = "Rank 24",
			icon = 5870325711,
			product = 3434321309,
			experience = 6895,
			rewards = {
				{ type = "emote", name = "Slime" },
				{ type = "charm", name = "Marcellius", premium = true }
			}
		},
		{
			name = "Rank 25",
			icon = 5870325711,
			product = 3434321317,
			experience = 7550,
			rewards = {
				{ type = "skin", tower = "Crook Boss", skin = "Null" },
				{ type = "skin", tower = "Mercenary Base", skin = "Graveyard", premium = true }
			}
		},
		{
			name = "Rank 26",
			icon = 5870325711,
			product = 3434321325,
			experience = 8240,
			rewards = {
				{ type = "stat", stat = "Experience", amount = 375 },
				{ type = "nametag", name = "Null Dimension", premium = true }
			}
		},
		{
			name = "Rank 27",
			icon = 5870325711,
			product = 3434321340,
			experience = 8965,
			rewards = {
				{ type = "stat", stat = "Coins", amount = 650 },
				{ type = "stat", stat = "TimescaleTickets", amount = 4, premium = true }
			}
		},
		{
			name = "Rank 28",
			icon = 5870325711,
			product = 3434321358,
			experience = 9725,
			rewards = {
				{ type = "consumable", name = "Necromancer's Tome", amount = 6 },
				{ type = "emote", name = "Necromancer's Tome", premium = true }
			}
		},
		{
			name = "Rank 29",
			icon = 5870325711,
			product = 3434321367,
			experience = 10520,
			rewards = {
				{ type = "nametag", name = "Solar Eclipse" },
				{ type = "sticker", name = "Poor Titus", premium = true }
			}
		},
		{
			name = "Rank 30",
			icon = 5870325711,
			product = 3434321377,
			experience = 11350,
			rewards = {
				{ type = "skin", tower = "Minigunner", skin = "Cursed" },
				{ type = "skin", tower = "Brawler", skin = "Werewolf", premium = true }
			}
		},
		{
			name = "Rank 31",
			icon = 5870325711,
			product = 3434321387,
			experience = 12215,
			rewards = {
				{ type = "stat", stat = "Experience", amount = 400 },
				{ type = "crate", name = "Premium", premium = true }
			}
		},
		{
			name = "Rank 32",
			icon = 5870325711,
			product = 3434321391,
			experience = 13115,
			rewards = {
				{ type = "stat", stat = "Coins", amount = 800 },
				{ type = "nametag", name = "Cultist Runes", premium = true }
			}
		},
		{
			name = "Rank 33",
			icon = 5870325711,
			product = 3434321399,
			experience = 14050,
			rewards = {
				{ type = "consumable", name = "Nuke", amount = 2 },
				{ type = "crate", name = "High Grade", amount = 3, premium = true }
			}
		},
		{
			name = "Rank 34",
			icon = 5870325711,
			product = 3434321415,
			experience = 15025,
			rewards = {
				{ type = "crate", name = "Premium" },
				{ type = "charm", name = "Rift Walker", premium = true }
			}
		},
		{
			name = "Rank 35",
			icon = 5870325711,
			product = 3434321419,
			experience = 16035,
			rewards = {
				{ type = "skin", tower = "Farm", skin = "Null Soul" },
				{ type = "skin", tower = "Engineer", skin = "Ghost", premium = true }
			}
		},
		{
			name = "Rank 36",
			icon = 5870325711,
			product = 3434321426,
			experience = 17085,
			rewards = {
				{ type = "stat", stat = "Experience", amount = 500 },
				{ type = "consumable", name = "Molten Monster", amount = 2, premium = true }
			}
		},
		{
			name = "Rank 37",
			icon = 5870325711,
			product = 3434321436,
			experience = 18170,
			rewards = {
				{ type = "stat", stat = "Coins", amount = 1000 },
				{ type = "stat", stat = "SpinTickets", amount = 5, premium = true }
			}
		},
		{
			name = "Rank 38",
			icon = 5870325711,
			product = 3434321448,
			experience = 19295,
			rewards = {
				{ type = "nametag", name = "Unholy Fire" },
				{ type = "sticker", name = "Ok Walker", premium = true }
			}
		},
		{
			name = "Rank 39",
			icon = 5870325711,
			product = 3434321455,
			experience = 20455,
			rewards = {
				{ type = "charm", name = "Kronos" },
				{ type = "emote", name = "Free Spirit", premium = true }
			}
		},
		{
			name = "Rank 40",
			icon = 5870325711,
			product = 3434321466,
			experience = 21655,
			rewards = {
				{ type = "skin", tower = "Commander", skin = "Werewolf" },
				{ type = "skin", tower = "Pursuit", skin = "Dragon", premium = true }
			}
		}
	}
})