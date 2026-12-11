local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 7,
	HealthPerDifficulty = { Easy = 20, Mega = 30, Impossible = 40 },
	MaxHealth = 6,
	Reward = { Easy = 20, Mega = 45, Impossible = 45 },
	Attributes = {},
	Description = "Exiled by Knight Zargus to the frozen wastelands of The North, these barbarians perished after running out of supplies and refusing to eat the local rocks and crystals. The harsh climate preserved their bodies until defectors from Canavus' army formed the Necroborn tribe. There, their mysterious leader raised the fallen barbarians from death, transforming them into Korblox Guards."
}