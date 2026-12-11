local ReplicatedStorage = game:GetService("ReplicatedStorage")
require(ReplicatedStorage.Shared.Modules.Enum)

return {
	EnemySpawns = {
		"Guard Plush",
		"Actor3",
		"Actor2",
		"Actor1",
		"Marionette",
		"Sock Puppet",
		"Voodoo Doll",
		"Knight Plush"
	},
	MinInterval = 0.5,
	MaxInterval = 5,
	IntervalScalingCoefficient = 0.15000000000000002,
	HealthScalingCoefficient = 0.07500000000000001,
	HealthCutoffScalingCoefficient = 3,
	StartingHealth = 30,
	Music = "HandsBoss",
	WaveInterval = NumberRange.new(15, 60),
	WaveCooldown = NumberRange.new(35, 50)
}