local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	title = "Lightbringer",
	description = "Unlocked from the \"Lightbringer\" achievement.",
	rarity = Enum2.FlairRarity.Common,
	color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 223, 134)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(253, 255, 124)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255))
	})
}