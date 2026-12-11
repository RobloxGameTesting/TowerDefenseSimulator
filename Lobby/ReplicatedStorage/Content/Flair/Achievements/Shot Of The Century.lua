local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	title = "Shot Of The Century",
	description = "Unlocked from the \"Shot Of The Century\" achievement.",
	rarity = Enum2.FlairRarity.Common,
	color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 223, 134)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 124, 238)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255))
	})
}