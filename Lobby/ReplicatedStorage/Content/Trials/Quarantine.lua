return {
	title = "Quarantine",
	description = "Towers cannot be placed 10 studs next to each other.",
	trial = true,
	trialModifiers = { "Quarantine" },
	trialMap = "Dusty Bridges",
	icon = 84005317290977,
	consumablesDisabled = true,
	skillsDisabled = false,
	challengeRewards = {
		experience = 185,
		coins = 1000,
		crates = {
			{ type = "High Grade", amount = 2 }
		},
		tickets = { Timescale = 3, Spin = 2 },
		modifiers = { "Quarantine" }
	}
}