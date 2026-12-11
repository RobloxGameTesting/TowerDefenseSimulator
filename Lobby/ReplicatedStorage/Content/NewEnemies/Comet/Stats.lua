return {
	Description = "A Comet is dark rock on the outside and molten underneath, as though someone had put armor on a molten fallen star. It radiates a vibrant heat, and glows in an area around it. Wherever a Comet walks, it leaves a healing trail behind for others to follow. They will also will be used as a heating element, and it doesn’t seem too thrilled about it.",
	Scale = 1.2,
	Speed = 10,
	MaxHealth = 200,
	HealthPerDifficulty = {
		Act2 = 350,
		Act2Easy = 175,
		Act3 = 300,
		Act3Easy = 150,
		Act4 = 70,
		Act4Easy = 35
	},
	Reward = {
		Act2 = 300,
		Act2Easy = 150,
		Act3 = 450,
		Act3Easy = 300,
		Act4 = 70,
		Act4Easy = 55
	},
	Attributes = {},
	TrailData = {
		Lifetime = 2.5,
		HealPerSecond = 65,
		Width = 4,
		SegmentRate = 0.1,
		HealTickRate = 0.25
	}
}