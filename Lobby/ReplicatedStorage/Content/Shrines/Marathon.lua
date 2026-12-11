local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	icon = 82074457034461,
	displayName = "Marathon",
	description = `Enemies gain a {50}% speed buff for {4} waves.`,
	colors = { Color3.fromRGB(62, 202, 255), Color3.fromRGB(80, 109, 255) },
	stats = {
		{ label = "Duration", value = 4, suffix = " Waves" },
		{ displayValue = `+{50}%`, label = "Enemy Speed", value = 1.5 }
	},
	durationWaves = 4,
	reward = { type = Enum2.CurrencyType.Gems, amount = 40 },
	effects = {
		enemyStatusEffects = { Enum2.StatusEffect.Marathon }
	}
}