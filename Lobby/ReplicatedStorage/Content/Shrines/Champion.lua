local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	icon = 110000819256277,
	displayName = "Champion",
	description = `Enemies spawn with {40}% more health for {3} waves.`,
	colors = { Color3.fromRGB(255, 72, 72), Color3.fromRGB(255, 166, 74) },
	stats = {
		{ label = "Duration", value = 3, suffix = " Waves" },
		{ displayValue = "Bloated", label = "Enemy Modifier", value = "Bloated" },
		{ displayValue = `+{40}%`, label = "Enemy Health", value = 1.4 }
	},
	durationWaves = 3,
	reward = { type = Enum2.CurrencyType.Gems, amount = 60 },
	effects = {
		enemyStatusEffects = {
			{
				Modifier = Enum2.Modifier.Bloated,
				Parameters = { HealthMultiplier = 1.4 }
			}
		}
	}
}