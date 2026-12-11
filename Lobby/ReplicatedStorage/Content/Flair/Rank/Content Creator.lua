local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	title = "Content Creator",
	description = "Unlocked for being a \"Content Creator\"",
	rarity = Enum2.FlairRarity.Exclusive,
	color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(206, 0, 3)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(206, 0, 3))
	}),
	colorRotation = 90,
	strokeWidth = 1,
	strokeColor = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 0, 0)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0))
	}),
	strokeColorRotation = 90
}