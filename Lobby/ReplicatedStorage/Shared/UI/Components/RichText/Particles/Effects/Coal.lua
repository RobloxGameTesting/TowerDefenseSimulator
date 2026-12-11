local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

return {
	Create("ParticleEmitter", {
		Name = "Dirt",
		Acceleration = Vector3.new(0.5, -0.5, 0),
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(93, 93, 93)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(93, 93, 93))
		}),
		Drag = 4,
		Lifetime = NumberRange.new(1.5),
		LightEmission = 1,
		LockedToPart = true,
		Rate = 5,
		Rotation = NumberRange.new(-180, 180),
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.4, 0.25), NumberSequenceKeypoint.new(1, 0.3, 0.3) }),
		Speed = NumberRange.new(0),
		SpreadAngle = Vector2.new(10, 10),
		Texture = "rbxassetid://1084987899",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.5, 0.744),
			NumberSequenceKeypoint.new(1, 1)
		}),
		ZOffset = -0.2
	}),
	Create("ParticleEmitter", {
		Name = "Smoke",
		Acceleration = Vector3.new(0.5, -0.5, 0),
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(24, 24, 24)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(24, 24, 24))
		}),
		Drag = 4,
		Lifetime = NumberRange.new(1.5),
		LockedToPart = true,
		Rate = 5,
		Rotation = NumberRange.new(-180, 180),
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.4, 0.25), NumberSequenceKeypoint.new(1, 0.3, 0.3) }),
		Speed = NumberRange.new(0),
		SpreadAngle = Vector2.new(10, 10),
		Texture = "rbxassetid://1084987899",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.5, 0.744),
			NumberSequenceKeypoint.new(1, 1)
		}),
		ZOffset = -0.2
	}),
	Create("ParticleEmitter", {
		Name = "Spread",
		Acceleration = Vector3.new(0, -15, 0),
		Drag = 6,
		Lifetime = NumberRange.new(0.4, 0.75),
		LightEmission = 0.5,
		LockedToPart = true,
		Orientation = Enum.ParticleOrientation.VelocityParallel,
		Rate = 5,
		RotSpeed = NumberRange.new(300),
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.15), NumberSequenceKeypoint.new(1, 0.15) }),
		Speed = NumberRange.new(6, 8),
		SpreadAngle = Vector2.new(60, 60),
		Texture = "rbxassetid://13925567750",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.701, 0),
			NumberSequenceKeypoint.new(1, 1)
		})
	})
}