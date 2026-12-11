local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Name = "CHOMP",
	Description = "Just one bite",
	Creator = "squeezewhiz",
	Icon = 127913276919268,
	Sound = 139200500147456,
	Duration = 3,
	Rarity = Enum2.StickerRarity.Common
}