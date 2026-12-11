local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Poses = {
		Neutral = CFrame.new(0.2, 0.5, 0) * CFrame.Angles(0, -0.4363323129985824, 0)
	}
}