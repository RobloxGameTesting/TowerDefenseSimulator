local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	title = "Void Pioneer",
	description = "Unlocked from the \"Void Pioneer\" achievement.",
	rarity = Enum2.FlairRarity.Common,
	color = ColorSequence.new(Color3.fromRGB(72, 0, 112), Color3.fromRGB(148, 0, 37))
}