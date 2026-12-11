local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Speed = 3.5,
	HealthPerDifficulty = { Easy = 50, Mega = 75, Impossible = 90 },
	MaxHealth = 6,
	Defense = 25,
	Reward = { Easy = 50, Mega = 100, Impossible = 100 },
	Attributes = {},
	Description = "Infused with the Cold Fire from the Frost Flame tribe, the Korblox Undead were created from the bodies of fallen Bloodbringers. Lacking heads, the Skullhelm tribe adorned them with the skulls of mages who had died in battle at Wizard's Tower. Rumors suggest that one of the Korblox Undead bears the skull of the Dark Wizard."
}