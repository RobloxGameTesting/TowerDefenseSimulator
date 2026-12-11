local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Poses = {
		["Neutral"] = CFrame.new(0, 0.2, -1.25) * CFrame.Angles(0, 0, 0),
		Aggressive = CFrame.new(0, 0.2, -1.25) * CFrame.Angles(0, 0, 0),
		Happy = CFrame.new(0, 0.2, -1.25) * CFrame.Angles(0, 0, 0),
		Scared = CFrame.new(0, 0.2, -1.25) * CFrame.Angles(0, 0, 0),
		Spinning = CFrame.new(0.5, 0.2, -1.25) * CFrame.Angles(0, 0, 0),
		Despair = CFrame.new(0, 0.2, -1.25) * CFrame.Angles(0, 0, 0)
	},
	Blip = 8723348363
}