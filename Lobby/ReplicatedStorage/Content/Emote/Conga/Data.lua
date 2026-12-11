local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Rarity = Enum2.SkinRarity.Common,
	Category = Enum2.TowerCategory.Starter,
	WalkSpeed = 4,
	JumpPower = 0,
	AnimationId = 15114514196,
	SoundId = 15114699797,
	Description = "Conga! Conga!",
	Creator = "STEALTH_NOVA",
	Icon = 15185656478,
	Interaction = Enum2.EmoteInteractType.Multi,
	InteractionText = "Join!"
}