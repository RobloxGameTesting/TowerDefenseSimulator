local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Poses = {
		Neutral = CFrame.new(0, 0.75, -2) * CFrame.Angles(0, 0, 0)
	},
	DisplayName = "???"
}