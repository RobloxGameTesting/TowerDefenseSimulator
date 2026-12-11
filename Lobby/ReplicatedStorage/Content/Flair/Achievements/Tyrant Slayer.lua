local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	title = "Tyrant Slayer",
	description = "Unlocked from the \"Tyrant Slayer\" achievement.",
	rarity = Enum2.FlairRarity.Common,
	color = ColorSequence.new(Color3.new(1, 1, 1))
}