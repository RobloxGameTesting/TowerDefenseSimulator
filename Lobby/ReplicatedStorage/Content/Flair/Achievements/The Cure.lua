local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	title = "The Cure",
	description = "Unlocked from the \"The Cure\" achievement.",
	rarity = Enum2.FlairRarity.Common,
	color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(50, 255, 19)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(13, 152, 159))
	}),
	colorRotation = 90,
	strokeWidth = 1,
	strokeColor = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 0, 0)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0))
	}),
	strokeColorRotation = 90
}