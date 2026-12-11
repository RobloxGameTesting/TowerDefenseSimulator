local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	[Enum2.SkinRarity.Common] = Color3.fromRGB(162, 162, 162),
	[Enum2.SkinRarity.Uncommon] = Color3.fromRGB(85, 255, 127),
	[Enum2.SkinRarity.Rare] = Color3.fromRGB(0, 170, 255),
	[Enum2.SkinRarity.Legendary] = Color3.fromRGB(170, 85, 255),
	[Enum2.SkinRarity.Golden] = Color3.fromRGB(255, 223, 0),
	[Enum2.SkinRarity.Exclusive] = Color3.fromRGB(255, 0, 0),
	[Enum2.SkinRarity.Event] = Color3.fromRGB(255, 0, 0),
	[Enum2.SkinRarity.Ultimate] = Color3.fromRGB(255, 67, 174),
	[Enum2.SkinRarity.Developer] = Color3.fromRGB(0, 255, 255),
	[Enum2.SkinRarity.Utility] = Color3.fromRGB(252, 129, 13)
}