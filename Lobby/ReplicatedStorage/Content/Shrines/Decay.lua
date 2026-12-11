local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	icon = 139579807635635,
	displayName = "Decay",
	description = `Base loses {5}% max HP every {5} seconds for {5} waves.`,
	colors = { Color3.fromRGB(84, 220, 107), Color3.fromRGB(45, 115, 78) },
	stats = {
		{ label = "Duration", value = 5, suffix = " Waves" },
		{ displayValue = `-{5}%`, label = "Base HP", value = 0.05 },
		{ displayValue = `{5}s`, label = "Interval", value = 5 }
	},
	durationWaves = 5,
	reward = { type = Enum2.CurrencyType.Gems, amount = 40 },
	effects = {
		healthDrain = { percentMaxHealth = 0.05, interval = 5 }
	}
}