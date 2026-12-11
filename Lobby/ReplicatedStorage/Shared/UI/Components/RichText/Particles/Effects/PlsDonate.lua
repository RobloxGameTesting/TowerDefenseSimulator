local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

return {
	Create("ParticleEmitter", {
		Name = "Spark",
		Brightness = 4,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(249, 116, 0)),
			ColorSequenceKeypoint.new(0.484, Color3.fromRGB(249, 218, 63)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(249, 116, 0))
		}),
		Drag = 4,
		Lifetime = NumberRange.new(0.6, 1.2),
		LightEmission = 1,
		LockedToPart = true,
		Rate = 8,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.346, 0.275, 0.0509),
			NumberSequenceKeypoint.new(0.5, 0.0916),
			NumberSequenceKeypoint.new(0.647, 0.255, 0.0509),
			NumberSequenceKeypoint.new(1, 0)
		}),
		Speed = NumberRange.new(0),
		SpreadAngle = Vector2.new(-360, 360),
		Texture = "rbxassetid://16845939768",
		ZOffset = 2
	}),
	Create("ParticleEmitter", {
		Name = "Bobux",
		LockedToPart = true,
		Acceleration = Vector3.new(0, -12, 0),
		Brightness = 4,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 157, 0)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 157, 0))
		}),
		Drag = 5,
		FlipbookFramerate = NumberRange.new(22, 32),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4,
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(0.5, 1.4),
		LightEmission = 0.1,
		Rate = 6.69,
		RotSpeed = NumberRange.new(-222, 222),
		Rotation = NumberRange.new(-360, 360),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.292, 0.146),
			NumberSequenceKeypoint.new(0.1, 0.284, 0.146),
			NumberSequenceKeypoint.new(0.2, 0.261, 0.146),
			NumberSequenceKeypoint.new(0.3, 0.225, 0.146),
			NumberSequenceKeypoint.new(0.4, 0.181, 0.146),
			NumberSequenceKeypoint.new(0.5, 0.134, 0.134),
			NumberSequenceKeypoint.new(0.6, 0.0889, 0.0889),
			NumberSequenceKeypoint.new(0.7, 0.051, 0.051),
			NumberSequenceKeypoint.new(0.8, 0.0228, 0.0228),
			NumberSequenceKeypoint.new(0.9, 0.00565, 0.00565),
			NumberSequenceKeypoint.new(1, 0)
		}),
		Speed = NumberRange.new(0, 7.09),
		SpreadAngle = Vector2.new(44, 44),
		Texture = "rbxassetid://125033081588842",
		ZOffset = -1
	}),
	Create("ParticleEmitter", {
		Name = "BobuxFlipped",
		LockedToPart = true,
		Acceleration = Vector3.new(0, -12, 0),
		Brightness = 4,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 157, 0)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 157, 0))
		}),
		Drag = 5,
		FlipbookFramerate = NumberRange.new(22, 32),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4,
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(0.5, 1.4),
		LightEmission = 0.1,
		Rate = 6.69,
		RotSpeed = NumberRange.new(-222, 222),
		Rotation = NumberRange.new(-360, 360),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.292, 0.146),
			NumberSequenceKeypoint.new(0.1, 0.284, 0.146),
			NumberSequenceKeypoint.new(0.2, 0.261, 0.146),
			NumberSequenceKeypoint.new(0.3, 0.225, 0.146),
			NumberSequenceKeypoint.new(0.4, 0.181, 0.146),
			NumberSequenceKeypoint.new(0.5, 0.134, 0.134),
			NumberSequenceKeypoint.new(0.6, 0.0889, 0.0889),
			NumberSequenceKeypoint.new(0.7, 0.051, 0.051),
			NumberSequenceKeypoint.new(0.8, 0.0228, 0.0228),
			NumberSequenceKeypoint.new(0.9, 0.00565, 0.00565),
			NumberSequenceKeypoint.new(1, 0)
		}),
		Speed = NumberRange.new(0, 7.09),
		SpreadAngle = Vector2.new(44, 44),
		Texture = "rbxassetid://88662580454301",
		ZOffset = -1
	})
}