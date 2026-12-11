local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local SharedDailyRewards = {}

local colors = {
	[Enum2.CrateItemRarity.Common] = Color3.fromRGB(255, 255, 255),
	[Enum2.CrateItemRarity.Uncommon] = Color3.fromRGB(85, 255, 127),
	[Enum2.CrateItemRarity.Rare] = Color3.fromRGB(0, 170, 255),
	[Enum2.CrateItemRarity.Epic] = Color3.fromRGB(170, 85, 255),
	[Enum2.CrateItemRarity.Legendary] = Color3.fromRGB(255, 223, 0),
	[Enum2.CrateItemRarity.Mythic] = Color3.fromRGB(255, 0, 255),
	[Enum2.CrateItemRarity.Exclusive] = Color3.fromRGB(255, 0, 0)
}
SharedDailyRewards.CrateItemRarityColors = colors

SharedDailyRewards.SpinRewardSegments = {
	Enum2.CrateItemRarity.Common,
	Enum2.CrateItemRarity.Common,
	Enum2.CrateItemRarity.Uncommon,
	Enum2.CrateItemRarity.Uncommon,
	Enum2.CrateItemRarity.Rare,
	Enum2.CrateItemRarity.Epic,
	Enum2.CrateItemRarity.Legendary,
	Enum2.CrateItemRarity.Mythic
}

SharedDailyRewards.SpinRewardWeights = {
	[Enum2.CrateItemRarity.Common] = 50,
	[Enum2.CrateItemRarity.Uncommon] = 25,
	[Enum2.CrateItemRarity.Rare] = 15,
	[Enum2.CrateItemRarity.Epic] = 7.5,
	[Enum2.CrateItemRarity.Legendary] = 2,
	[Enum2.CrateItemRarity.Mythic] = 0.5,
	[Enum2.CrateItemRarity.Exclusive] = 0
}

SharedDailyRewards.SpinRewardPool = {
	[Enum2.CrateItemRarity.Common] = {
		{
			type = "Currency",
			value = { "Coins", 50 }
		},
		{
			type = "Consumable",
			value = { "Grenade", 2 }
		},
		{
			type = "Consumable",
			value = { "Flash Bang", 2 }
		},
		{
			type = "Consumable",
			value = { "Barricade", 2 }
		},
		{
			type = "Currency",
			value = { "Revive", 1 }
		},
		{
			type = "Currency",
			value = { "Timescale", 1 }
		}
	},
	[Enum2.CrateItemRarity.Uncommon] = {
		{
			type = "Currency",
			value = { "Coins", 250 }
		},
		{
			type = "Crate",
			value = { "Low Grade" }
		},
		{
			type = "Crate",
			value = { "Basic" }
		}
	},
	[Enum2.CrateItemRarity.Rare] = {
		{
			type = "Crate",
			value = { "Mid Grade" }
		},
		{
			type = "Consumable",
			value = { "Blizzard Bomb", 1 }
		}
	},
	[Enum2.CrateItemRarity.Epic] = {
		{
			type = "Crate",
			value = { "Premium" }
		},
		{
			type = "Currency",
			value = { "Timescale", 3 }
		},
		{
			type = "Currency",
			value = { "Revive", 3 }
		},
		{
			type = "Crate",
			value = { "High Grade" }
		}
	},
	[Enum2.CrateItemRarity.Legendary] = {
		{
			type = "Consumable",
			value = { "Nuke", 1 }
		},
		{
			type = "Currency",
			value = { "Coins", 2500 }
		}
	},
	[Enum2.CrateItemRarity.Mythic] = {
		{
			type = "Crate",
			value = { "Deluxe" }
		},
		{
			type = "Crate",
			value = { "High Grade", 4 }
		}
	},
	[Enum2.CrateItemRarity.Exclusive] = {}
}

SharedDailyRewards.DAILY_REWARDS_AB = {
	SPIN = {
		{
			type = "Currency",
			value = { "Coins", 50 }
		},
		{
			type = "Currency",
			value = { "Coins", 75 }
		},
		{
			type = "Currency",
			value = { "Spin", 1 }
		},
		{
			type = "Currency",
			value = { "Coins", 100 }
		},
		{
			type = "Currency",
			value = { "Spin", 1 }
		},
		{
			type = "Crate",
			value = { "Low Grade" }
		},
		{
			type = "Currency",
			value = { "Spin", 3 }
		},
		{
			type = "Currency",
			value = { "Coins", 125 }
		},
		{
			type = "Currency",
			value = { "Spin", 1 }
		},
		{
			type = "Currency",
			value = { "Coins", 175 }
		},
		{
			type = "Currency",
			value = { "Spin", 1 }
		},
		{
			type = "Currency",
			value = { "Timescale", 1 }
		},
		{
			type = "Crate",
			value = { "Mid Grade" }
		},
		{
			type = "Currency",
			value = { "Spin", 3 }
		},
		{
			type = "Currency",
			value = { "Coins", 200 }
		},
		{
			type = "Currency",
			value = { "Spin", 1 }
		},
		{
			type = "Currency",
			value = { "Coins", 300 }
		},
		{
			type = "Currency",
			value = { "Spin", 2 }
		},
		{
			type = "Currency",
			value = { "Timescale", 2 }
		},
		{
			type = "Crate",
			value = { "Mid Grade" }
		},
		{
			type = "Currency",
			value = { "Spin", 4 }
		},
		{
			type = "Currency",
			value = { "Coins", 400 }
		},
		{
			type = "Currency",
			value = { "Spin", 1 }
		},
		{
			type = "Currency",
			value = { "Coins", 500 }
		},
		{
			type = "Currency",
			value = { "Spin", 3 }
		},
		{
			type = "Currency",
			value = { "Timescale", 3 }
		},
		{
			type = "Crate",
			value = { "High Grade", 2 }
		},
		{
			type = "Consumable",
			value = { "Nuke", 1 }
		},
		{
			type = "Currency",
			value = { "Coins", 1000 }
		},
		{
			type = "Currency",
			value = { "Spin", 10 }
		}
	},
	BALANCED = {
		{
			type = "Currency",
			value = { "Coins", 50 }
		},
		{
			type = "Currency",
			value = { "Coins", 75 }
		},
		{
			type = "Currency",
			value = { "Coins", 100 }
		},
		{
			type = "Currency",
			value = { "Coins", 125 }
		},
		{
			type = "Currency",
			value = { "Spin", 1 }
		},
		{
			type = "Crate",
			value = { "Low Grade" }
		},
		{
			type = "Currency",
			value = { "Spin", 3 }
		},
		{
			type = "Currency",
			value = { "Coins", 125 }
		},
		{
			type = "Currency",
			value = { "Coins", 150 }
		},
		{
			type = "Currency",
			value = { "Coins", 175 }
		},
		{
			type = "Currency",
			value = { "Spin", 1 }
		},
		{
			type = "Currency",
			value = { "Timescale", 1 }
		},
		{
			type = "Crate",
			value = { "Mid Grade" }
		},
		{
			type = "Crate",
			value = { "Premium" }
		},
		{
			type = "Currency",
			value = { "Coins", 200 }
		},
		{
			type = "Currency",
			value = { "Coins", 250 }
		},
		{
			type = "Currency",
			value = { "Coins", 300 }
		},
		{
			type = "Currency",
			value = { "Spin", 2 }
		},
		{
			type = "Currency",
			value = { "Timescale", 2 }
		},
		{
			type = "Crate",
			value = { "Mid Grade" }
		},
		{
			type = "Crate",
			value = { "Premium" }
		},
		{
			type = "Currency",
			value = { "Coins", 400 }
		},
		{
			type = "Currency",
			value = { "Coins", 450 }
		},
		{
			type = "Currency",
			value = { "Coins", 500 }
		},
		{
			type = "Currency",
			value = { "Spin", 3 }
		},
		{
			type = "Currency",
			value = { "Timescale", 3 }
		},
		{
			type = "Crate",
			value = { "High Grade", 2 }
		},
		{
			type = "Consumable",
			value = { "Nuke", 1 }
		},
		{
			type = "Currency",
			value = { "Coins", 1000 }
		},
		{
			type = "Crate",
			value = { "Deluxe" }
		}
	},
	CONSUMABLES = {
		{
			type = "Currency",
			value = { "Coins", 50 }
		},
		{
			type = "Currency",
			value = { "Coins", 75 }
		},
		{
			type = "Consumable",
			value = { "AirStrike", 3 }
		},
		{
			type = "Currency",
			value = { "Coins", 100 }
		},
		{
			type = "Currency",
			value = { "Spin", 1 }
		},
		{
			type = "Crate",
			value = { "Low Grade" }
		},
		{
			type = "Crate",
			value = { "Premium" }
		},
		{
			type = "Currency",
			value = { "Coins", 125 }
		},
		{
			type = "Crate",
			value = { "Low Grade", 2 }
		},
		{
			type = "Currency",
			value = { "Coins", 175 }
		},
		{
			type = "Currency",
			value = { "Spin", 1 }
		},
		{
			type = "Currency",
			value = { "Timescale", 1 }
		},
		{
			type = "Crate",
			value = { "Mid Grade" }
		},
		{
			type = "Consumable",
			value = { "Blizzard Bomb", 1 }
		},
		{
			type = "Currency",
			value = { "Coins", 200 }
		},
		{
			type = "Currency",
			value = { "Spin", 1 }
		},
		{
			type = "Currency",
			value = { "Coins", 300 }
		},
		{
			type = "Currency",
			value = { "Spin", 2 }
		},
		{
			type = "Currency",
			value = { "Timescale", 2 }
		},
		{
			type = "Consumable",
			value = { "Blizzard Bomb", 2 }
		},
		{
			type = "Crate",
			value = { "Premium" }
		},
		{
			type = "Currency",
			value = { "Coins", 400 }
		},
		{
			type = "Currency",
			value = { "Spin", 1 }
		},
		{
			type = "Currency",
			value = { "Coins", 500 }
		},
		{
			type = "Currency",
			value = { "Spin", 3 }
		},
		{
			type = "Currency",
			value = { "Timescale", 3 }
		},
		{
			type = "Crate",
			value = { "High Grade", 2 }
		},
		{
			type = "Consumable",
			value = { "Nuke", 1 }
		},
		{
			type = "Currency",
			value = { "Coins", 1000 }
		},
		{
			type = "Crate",
			value = { "High Grade", 5 }
		}
	}
}

SharedDailyRewards.DailyRewards = SharedDailyRewards.DAILY_REWARDS_AB.BALANCED

function SharedDailyRewards.GetDailyRewards(list)
	if typeof(list) == "table" and #list > 0 then
		return list
	end

	return SharedDailyRewards.DailyRewards
end

return SharedDailyRewards