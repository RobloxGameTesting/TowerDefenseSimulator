local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

return {
	Create("ParticleEmitter", {
		Name = "Dirt",
		Acceleration = Vector3.new(0.5, -0.5, 0),
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(113, 98, 62)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(113, 98, 62))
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
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
			ColorSequenceKeypoint.new(0.524, Color3.fromRGB(255, 170, 0)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 115, 0))
		}),
		Drag = 6,
		Lifetime = NumberRange.new(0.4, 0.75),
		LightEmission = 0.5,
		LockedToPart = true,
		Orientation = Enum.ParticleOrientation.VelocityParallel,
		Rate = 3,
		RotSpeed = NumberRange.new(300),
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 0.1) }),
		Speed = NumberRange.new(6, 8),
		SpreadAngle = Vector2.new(60, 60),
		Texture = "rbxassetid://131637335676840",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.701, 0),
			NumberSequenceKeypoint.new(1, 1)
		})
	})
}