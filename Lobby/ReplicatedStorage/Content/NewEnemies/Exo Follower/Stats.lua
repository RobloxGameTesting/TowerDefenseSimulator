local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 6.5,
	HealthPerDifficulty = { Hard = 140, Easy = 100 },
	Health = 140,
	Defense = 0,
	Reward = { Easy = 250, Hard = 300 },
	Attributes = {},
	Description = "Once given a soul by Lefty, the Exo Follower becomes bonded to the Exo Guard. While created to perform a role, when it's not acting it will happily follow around almost anyone it finds interesting. Sometimes the Exo Follower will antagonize Narrator, but it only reminds him of the Old World days."
}