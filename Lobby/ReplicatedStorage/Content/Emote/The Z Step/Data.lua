local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Rarity = Enum2.SkinRarity.Event,
	Category = Enum2.TowerCategory.Starter,
	WalkSpeed = 4,
	JumpPower = 0,
	AnimationId = 15112379067,
	Description = "BLERGHHH. Brains.",
	Creator = "CapraKinetics",
	Icon = 15185655720,
	Interaction = Enum2.EmoteInteractType.Multi,
	InteractionText = "Zombify"
}