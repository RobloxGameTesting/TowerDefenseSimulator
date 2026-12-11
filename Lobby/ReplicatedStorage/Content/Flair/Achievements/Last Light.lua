local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	title = "Last Light",
	description = "Unlocked from the \"Last Light\" achievement.",
	rarity = Enum2.FlairRarity.Common,
	color = ColorSequence.new(Color3.new(1, 1, 1))
}