local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	icon = 105057631201818,
	displayName = "Beggar",
	description = `Upgrades cost +{20}% for {3} waves.`,
	colors = { Color3.fromRGB(232, 126, 46), Color3.fromRGB(255, 204, 92) },
	stats = {
		{ label = "Duration", value = 3, suffix = " Waves" },
		{ displayValue = `+{20}%`, label = "Upgrade Cost", value = 1.2 }
	},
	durationWaves = 3,
	reward = { type = Enum2.CurrencyType.Gems, amount = 50 },
	effects = { upgradeCostMultiplier = 1.2 }
}