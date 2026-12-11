local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Rarity = Enum2.SkinRarity.Event,
	Category = Enum2.TowerCategory.Starter,
	WalkSpeed = 4,
	JumpPower = 0,
	AnimationId = 15679982131,
	Description = "Give gifts!",
	Creator = "CapraKinetics",
	Icon = 15690408370,
	Interaction = Enum2.EmoteInteractType.Single,
	InteractionText = "Get Gift!"
}