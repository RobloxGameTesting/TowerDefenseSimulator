local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	title = "Outlaw",
	description = "Unlocked from the \"Outlaw\" achievement.",
	rarity = Enum2.FlairRarity.Common,
	color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 182, 65)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 34, 34))
	}),
	colorRotation = 90,
	strokeWidth = 1,
	strokeColor = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 0, 0)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0))
	}),
	strokeColorRotation = 90
}