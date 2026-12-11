local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	title = "tH3 GL1tcH",
	description = "Unlocked from the \"tH3 GL1tcH\" achievement.",
	rarity = Enum2.FlairRarity.Common,
	color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(195, 42, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(81, 0, 255))
	}),
	colorRotation = 90,
	strokeWidth = 1,
	strokeColor = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 0, 0)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0))
	}),
	strokeColorRotation = 90,
	strokeTransparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 0.5) })
}