local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	title = "Commander in Chief",
	description = "Unlocked from the \"Commander in Chief\" achievement.",
	rarity = Enum2.FlairRarity.Common,
	color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 110, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 110, 255))
	}),
	colorRotation = 90,
	strokeWidth = 1,
	strokeColor = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 0, 0)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0))
	}),
	strokeColorRotation = 90
}