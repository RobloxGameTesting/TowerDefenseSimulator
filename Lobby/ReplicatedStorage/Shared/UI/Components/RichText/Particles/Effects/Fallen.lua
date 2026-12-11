local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

return {
	Create("ParticleEmitter", {
		Name = "cloud1",
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 0, 0)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0))
		}),
		Lifetime = NumberRange.new(2, 2.6),
		LightInfluence = 1,
		LockedToPart = true,
		Rate = 4,
		RotSpeed = NumberRange.new(-25, 25),
		Rotation = NumberRange.new(0, 360),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.392, 0.245),
			NumberSequenceKeypoint.new(0.5, 0.539, 0.245),
			NumberSequenceKeypoint.new(1, 0.392, 0.245)
		}),
		Speed = NumberRange.new(0.167, 0.225),
		SpreadAngle = Vector2.new(360, -360),
		Texture = "rbxassetid://10848625536",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.2, 0.9, 0.05),
			NumberSequenceKeypoint.new(1, 1)
		}),
		ZOffset = -0.147
	}),
	Create("ParticleEmitter", {
		Name = "cloud2",
		Brightness = 5,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(180, 89, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(165, 101, 255))
		}),
		Lifetime = NumberRange.new(2, 2.6),
		LightEmission = 1,
		LockedToPart = true,
		Rate = 4,
		RotSpeed = NumberRange.new(-25, 25),
		Rotation = NumberRange.new(0, 360),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.441, 0.245),
			NumberSequenceKeypoint.new(0.5, 0.588, 0.245),
			NumberSequenceKeypoint.new(1, 0.441, 0.245)
		}),
		Speed = NumberRange.new(0.167, 0.225),
		SpreadAngle = Vector2.new(360, -360),
		Texture = "rbxassetid://10848625536",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.2, 0.8, 0.07),
			NumberSequenceKeypoint.new(1, 1)
		}),
		ZOffset = -0.147
	}),
	Create("ParticleEmitter", {
		Name = "Embers",
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(170, 85, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(170, 85, 255))
		}),
		Lifetime = NumberRange.new(2),
		LightEmission = 1,
		LightInfluence = 1,
		LockedToPart = true,
		Orientation = Enum.ParticleOrientation.VelocityParallel,
		Rate = 4,
		RotSpeed = NumberRange.new(100),
		Rotation = NumberRange.new(-90, 50),
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.375), NumberSequenceKeypoint.new(1, 0.1) }),
		Speed = NumberRange.new(0.5, 1),
		SpreadAngle = Vector2.new(360, 360),
		Texture = "rbxassetid://11820939189",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.0773, 0.075, 0.075),
			NumberSequenceKeypoint.new(0.135, 0.9, 0.1),
			NumberSequenceKeypoint.new(0.224, 0.0875, 0.0875),
			NumberSequenceKeypoint.new(0.323, 0.881, 0.119),
			NumberSequenceKeypoint.new(0.419, 0.125, 0.125),
			NumberSequenceKeypoint.new(0.484, 0.856, 0.144),
			NumberSequenceKeypoint.new(0.567, 0.106, 0.106),
			NumberSequenceKeypoint.new(0.627, 0.894, 0.106),
			NumberSequenceKeypoint.new(0.709, 0.125, 0.125),
			NumberSequenceKeypoint.new(0.779, 0.906, 0.0938),
			NumberSequenceKeypoint.new(0.862, 0.0687, 0.0687),
			NumberSequenceKeypoint.new(0.906, 0.906, 0.0359),
			NumberSequenceKeypoint.new(0.958, 0.0625, 0.0168),
			NumberSequenceKeypoint.new(1, 1)
		}),
		VelocityInheritance = 0.2
	})
}