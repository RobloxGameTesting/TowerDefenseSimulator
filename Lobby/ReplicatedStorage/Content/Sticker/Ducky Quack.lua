local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Name = "Quack",
	Description = "Ducky saying QUACK",
	Creator = "squeezewhiz",
	Icon = 92829693466200,
	Sound = 76089221836883,
	Duration = 4,
	Rarity = Enum2.StickerRarity.Common
}