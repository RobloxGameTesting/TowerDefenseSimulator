local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Poses = {
		Neutral = CFrame.new(0.2, 0.67, -1.8) * CFrame.Angles(
			-0.08726646259971647,
			-0.5235987755982988,
			0.06981317007977318
		)
	}
}