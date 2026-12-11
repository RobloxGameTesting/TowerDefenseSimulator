local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	icon = 108646135840550,
	displayName = "Vision",
	description = `Towers have {30}% less range for {3} waves.`,
	colors = { Color3.fromRGB(161, 92, 255), Color3.fromRGB(81, 184, 255) },
	stats = {
		{ label = "Duration", value = 3, suffix = " Waves" },
		{ displayValue = `-{30}%`, label = "Tower Range", value = 0.7 }
	},
	durationWaves = 3,
	reward = { type = Enum2.CurrencyType.Gems, amount = 50 },
	effects = { towerRangeMultiplier = 0.7 }
}