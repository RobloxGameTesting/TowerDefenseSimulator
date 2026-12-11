local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Name = "Lemonade Stand",
	Description = "Quench your summer thirst with ice cold lemonade.",
	Creator = "squeezewhiz",
	Icon = 76904677297233,
	Sound = 5020631118,
	Duration = 3,
	Rarity = Enum2.StickerRarity.Common
}