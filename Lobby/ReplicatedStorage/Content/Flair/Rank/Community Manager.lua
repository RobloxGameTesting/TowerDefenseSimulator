local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	title = "Community Manager",
	description = "Unlocked for being a \"Community Manager\"",
	rarity = Enum2.FlairRarity.Exclusive,
	color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 137, 3)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 137, 3))
	}),
	colorRotation = 90,
	strokeWidth = 1,
	strokeColor = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 0, 0)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0))
	}),
	strokeColorRotation = 90
}