local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	title = "VIP+",
	description = "A title for those who have purchased VIP+.",
	rarity = Enum2.FlairRarity.Exclusive,
	color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(179, 0, 238)),
		ColorSequenceKeypoint.new(0.197, Color3.fromRGB(0, 107, 238)),
		ColorSequenceKeypoint.new(0.365, Color3.fromRGB(0, 238, 139)),
		ColorSequenceKeypoint.new(0.524, Color3.fromRGB(0, 255, 38)),
		ColorSequenceKeypoint.new(0.711, Color3.fromRGB(255, 255, 0)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 85, 0))
	})
}