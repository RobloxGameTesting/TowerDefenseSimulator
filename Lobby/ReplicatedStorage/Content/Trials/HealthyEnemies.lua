return {
	title = "Healthy Enemies",
	description = "All enemies have bloated.",
	trial = true,
	trialModifiers = { "HealthyEnemies" },
	trialMap = "Four Seasons",
	icon = 81512230903222,
	consumablesDisabled = true,
	skillsDisabled = false,
	challengeRewards = {
		experience = 200,
		coins = 1000,
		crates = {
			{ type = "High Grade", amount = 1 }
		},
		tickets = { Timescale = 2, Spin = 1 },
		modifiers = { "HealthyEnemies" }
	}
}