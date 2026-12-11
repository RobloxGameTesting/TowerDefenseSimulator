local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	title = "Void Splitter",
	description = "Unlocked from the \"Void Splitter\" achievement.",
	rarity = Enum2.FlairRarity.Common,
	color = ColorSequence.new(Color3.fromRGB(89, 0, 148), Color3.fromRGB(35, 0, 69))
}