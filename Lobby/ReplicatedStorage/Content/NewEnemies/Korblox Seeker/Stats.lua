local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 3.5,
	HealthPerDifficulty = { Easy = 15, Mega = 25, Impossible = 30 },
	MaxHealth = 6,
	Reward = { Easy = 15, Mega = 35, Impossible = 35 },
	Attributes = {},
	Description = "After General Garam demanded peace among all 13 tribes, the Necroborn and Frost Flame Tribe collaborated to create the Korblox Seeker. The Necroborn raised the skeleton of a fallen Redcliff Cadet from the dead and imbued it with the Frost Flame's high resistances. Seekers will travel beyond the empire's territory to gather intelligence on their enemies."
}