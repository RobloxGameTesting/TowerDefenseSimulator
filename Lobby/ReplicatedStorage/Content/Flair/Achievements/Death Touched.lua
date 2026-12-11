local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	title = "Death Touched",
	description = "Unlocked from the \"Death Touched\" achievement.",
	rarity = Enum2.FlairRarity.Common,
	color = ColorSequence.new(Color3.new(0.196078, 0.67451, 0.992157), Color3.new(0.160784, 0.992157, 0.407843))
}