local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

return {
	Create("ParticleEmitter", {
		Name = "Flowers",
		Acceleration = Vector3.new(0, 0, 0.01),
		Brightness = 2,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(239, 168, 206)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(239, 168, 206))
		}),
		FlipbookFramerate = NumberRange.new(0),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2,
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(2, 4),
		LockedToPart = true,
		Rate = 3,
		RotSpeed = NumberRange.new(-33, 33),
		Rotation = NumberRange.new(-360, 360),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.0999, 0.228, 0.109),
			NumberSequenceKeypoint.new(1, 0.174, 0.0417)
		}),
		Speed = NumberRange.new(-0.025, 0.025),
		SpreadAngle = Vector2.new(-360, 360),
		Texture = "rbxassetid://99991692019312",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.137, 0.131, 0.1),
			NumberSequenceKeypoint.new(0.799, 0),
			NumberSequenceKeypoint.new(1, 1)
		}),
		ZOffset = -0.45
	}),
	Create("ParticleEmitter", {
		Name = "Leaves",
		Acceleration = Vector3.new(0, -1.31, 0.219),
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
			ColorSequenceKeypoint.new(0.268, Color3.fromRGB(217, 250, 179)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(67, 207, 57))
		}),
		Drag = 2,
		FlipbookFramerate = NumberRange.new(0),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2,
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(1, 3),
		LightEmission = 0.2,
		LockedToPart = true,
		Rate = 9,
		RotSpeed = NumberRange.new(-111, 111),
		Rotation = NumberRange.new(-360, 360),
		Shape = Enum.ParticleEmitterShape.Sphere,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.046, 0.254, 0.0693),
			NumberSequenceKeypoint.new(1, 0)
		}),
		Speed = NumberRange.new(1.2, 2.41),
		SpreadAngle = Vector2.new(88, 88),
		Texture = "rbxassetid://79792676186643",
		ZOffset = -1.12
	}),
	Create("ParticleEmitter", {
		Name = "Smoke",
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(207, 239, 0)),
			ColorSequenceKeypoint.new(0.273, Color3.fromRGB(56, 239, 0)),
			ColorSequenceKeypoint.new(0.543, Color3.fromRGB(8, 239, 162)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 239, 187))
		}),
		Drag = 6,
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4,
		FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
		Lifetime = NumberRange.new(3, 5),
		LockedToPart = true,
		Rate = 12,
		RotSpeed = NumberRange.new(-22, 22),
		Rotation = NumberRange.new(-360, 360),
		Shape = Enum.ParticleEmitterShape.Sphere,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.301),
			NumberSequenceKeypoint.new(0.1, 0.502),
			NumberSequenceKeypoint.new(0.2, 0.641),
			NumberSequenceKeypoint.new(0.3, 0.749),
			NumberSequenceKeypoint.new(0.4, 0.836),
			NumberSequenceKeypoint.new(0.5, 0.906),
			NumberSequenceKeypoint.new(0.6, 0.961),
			NumberSequenceKeypoint.new(0.7, 1),
			NumberSequenceKeypoint.new(0.8, 1.03),
			NumberSequenceKeypoint.new(0.9, 1.05),
			NumberSequenceKeypoint.new(1, 1.06),
			NumberSequenceKeypoint.new(1, 1.06)
		}),
		Speed = NumberRange.new(-0.301, 0.301),
		Texture = "rbxassetid://138210092362719",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.137, 0.131, 0.1),
			NumberSequenceKeypoint.new(1, 1)
		}),
		ZOffset = -1
	}),
	Create("ParticleEmitter", {
		Name = "StarCluster",
		Acceleration = Vector3.new(0, -0.176, 0),
		Brightness = 8,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(189, 255, 48)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(189, 255, 48))
		}),
		Drag = 3,
		FlipbookFramerate = NumberRange.new(0),
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(1, 2),
		LightEmission = 1,
		LockedToPart = true,
		Rate = 12,
		RotSpeed = NumberRange.new(-5, 5),
		Rotation = NumberRange.new(-360, 360),
		Shape = Enum.ParticleEmitterShape.Sphere,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.528, 0.176),
			NumberSequenceKeypoint.new(0.1, 0.549, 0.176),
			NumberSequenceKeypoint.new(0.2, 0.569, 0.176),
			NumberSequenceKeypoint.new(0.3, 0.589, 0.176),
			NumberSequenceKeypoint.new(0.4, 0.61, 0.176),
			NumberSequenceKeypoint.new(0.5, 0.632, 0.176),
			NumberSequenceKeypoint.new(0.6, 0.656, 0.176),
			NumberSequenceKeypoint.new(0.7, 0.682, 0.176),
			NumberSequenceKeypoint.new(0.8, 0.712, 0.176),
			NumberSequenceKeypoint.new(0.9, 0.748, 0.176),
			NumberSequenceKeypoint.new(1, 0.793, 0.176),
			NumberSequenceKeypoint.new(1, 0.793, 0.176)
		}),
		Speed = NumberRange.new(0.0881, 0.44),
		SpreadAngle = Vector2.new(-360, 360),
		Texture = "rbxassetid://17696603161",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.497, 0.469, 0.113),
			NumberSequenceKeypoint.new(1, 1)
		}),
		ZOffset = -0.05
	})
}