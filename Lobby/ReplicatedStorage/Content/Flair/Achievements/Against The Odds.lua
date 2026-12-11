local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	title = "Against The Odds",
	description = "Unlocked from the \"Against The Odds\" achievement.",
	rarity = Enum2.FlairRarity.Common,
	color = ColorSequence.new(Color3.new(0.764706, 0.196078, 0.992157), Color3.new(0.478431, 0.160784, 0.992157))
}