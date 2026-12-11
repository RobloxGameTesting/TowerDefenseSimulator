local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	DisplayName = "Null Goon",
	Description = "The Null Goons stumbled forward in formation. Each carried weapons identical to the originals. One Goon spat on the ground and muttered, \"Cheech ain't gonna' like this.\" But as the Null Goons raised their weapons, the originals did the same. “We'll tell 'em we had'ta deliver a pizza.” Said another.",
	Speed = 4.5,
	Scale = 1.1,
	Health = 300,
	HealthPerDifficulty = {
		Act1Easy = 75,
		Act3Easy = 75,
		Act1 = 150,
		Act2 = 750,
		Act3 = 200
	},
	Reward = 75,
	Attributes = { Enum2.Modifier.Hidden }
}