local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	title = "Blade Master",
	description = "Unlocked from the \"Blade Master\" achievement.",
	rarity = Enum2.FlairRarity.Common,
	color = ColorSequence.new(Color3.fromRGB(214, 137, 255), Color3.fromRGB(255, 137, 224))
}