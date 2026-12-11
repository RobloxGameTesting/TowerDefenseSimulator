local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 3.5,
	HealthPerDifficulty = { Easy = 1000, Mega = 1800, Impossible = 2200 },
	Reward = 2500,
	RewardThreshold = 0.2,
	MaxHealth = 6,
	Attributes = { Enum2.Modifier.StunImmune, Enum2.Modifier.FreezeImmune },
	Description = "The Redcliff Traitor comprises both high ranking Korblox and Redcliff warriors. Forcibly merged by a powerful entity, there may be greater threats lurking in the shadows—dangers that both empires have yet to notice."
}