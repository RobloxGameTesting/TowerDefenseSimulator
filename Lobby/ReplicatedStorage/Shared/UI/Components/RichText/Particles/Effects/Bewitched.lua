local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

return {
	Create("ParticleEmitter", {
		Name = "BaseSmoke",
		Brightness = 0.5,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(62, 0, 106)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(62, 0, 106))
		}),
		FlipbookFramerate = NumberRange.new(0),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2,
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(2, 4),
		LockedToPart = true,
		Rate = 12,
		Rotation = NumberRange.new(-360, 360),
		Shape = Enum.ParticleEmitterShape.Cylinder,
		ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.25, 0.125),
			NumberSequenceKeypoint.new(0.1, 0.372, 0.125),
			NumberSequenceKeypoint.new(0.2, 0.468, 0.125),
			NumberSequenceKeypoint.new(0.3, 0.544, 0.125),
			NumberSequenceKeypoint.new(0.4, 0.605, 0.125),
			NumberSequenceKeypoint.new(0.5, 0.653, 0.125),
			NumberSequenceKeypoint.new(0.6, 0.69, 0.125),
			NumberSequenceKeypoint.new(0.7, 0.717, 0.125),
			NumberSequenceKeypoint.new(0.8, 0.736, 0.125),
			NumberSequenceKeypoint.new(0.9, 0.747, 0.125),
			NumberSequenceKeypoint.new(1, 0.75, 0.125),
			NumberSequenceKeypoint.new(1, 0.75, 0.125)
		}),
		Speed = NumberRange.new(0),
		Texture = "rbxassetid://80397661829393",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.499, 0),
			NumberSequenceKeypoint.new(1, 1)
		}),
		ZOffset = -1.5
	}),
	Create("ParticleEmitter", {
		Name = "Dots",
		Brightness = 4,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 149, 0)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 149, 0))
		}),
		Drag = 3,
		FlipbookFramerate = NumberRange.new(0),
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(3, 6),
		LightEmission = 1,
		LockedToPart = true,
		Rate = 4,
		RotSpeed = NumberRange.new(-33, 33),
		Rotation = NumberRange.new(-360, 360),
		ShapePartial = 0.4,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.13, 0.24, 0.0386),
			NumberSequenceKeypoint.new(0.3, 0.129, 0.0536),
			NumberSequenceKeypoint.new(0.4, 0.442, 0.0728),
			NumberSequenceKeypoint.new(0.5, 0.332, 0.0921),
			NumberSequenceKeypoint.new(0.6, 0.0737, 0.0731),
			NumberSequenceKeypoint.new(0.698, 0.147, 0.0551),
			NumberSequenceKeypoint.new(0.799, 0.405, 0.0749),
			NumberSequenceKeypoint.new(0.895, 0.276, 0.0951),
			NumberSequenceKeypoint.new(1, 0)
		}),
		Speed = NumberRange.new(-2, 2),
		SpreadAngle = Vector2.new(-360, 360),
		Texture = "rbxassetid://11800717040",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.497, 0.462, 0.137),
			NumberSequenceKeypoint.new(1, 1)
		}),
		ZOffset = 1.2
	}),
	Create("ParticleEmitter", {
		Name = "CoreSmoke",
		Brightness = 3,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 136, 0)),
			ColorSequenceKeypoint.new(0.448, Color3.fromRGB(255, 217, 0)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 136, 0))
		}),
		Drag = 4,
		FlipbookFramerate = NumberRange.new(0),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2,
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(2, 4),
		LockedToPart = true,
		Rate = 12,
		Rotation = NumberRange.new(-360, 360),
		Shape = Enum.ParticleEmitterShape.Sphere,
		ShapeInOut = Enum.ParticleEmitterShapeInOut.Inward,
		ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.141, 0.0703),
			NumberSequenceKeypoint.new(0.1, 0.209, 0.0703),
			NumberSequenceKeypoint.new(0.2, 0.263, 0.0703),
			NumberSequenceKeypoint.new(0.3, 0.306, 0.0703),
			NumberSequenceKeypoint.new(0.4, 0.34, 0.0703),
			NumberSequenceKeypoint.new(0.5, 0.368, 0.0703),
			NumberSequenceKeypoint.new(0.6, 0.388, 0.0703),
			NumberSequenceKeypoint.new(0.7, 0.404, 0.0703),
			NumberSequenceKeypoint.new(0.8, 0.414, 0.0703),
			NumberSequenceKeypoint.new(0.9, 0.42, 0.0703),
			NumberSequenceKeypoint.new(1, 0.422, 0.0703),
			NumberSequenceKeypoint.new(1, 0.422, 0.0703)
		}),
		Speed = NumberRange.new(0.5),
		Texture = "rbxassetid://16815669870",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.501, 0.506, 0.2),
			NumberSequenceKeypoint.new(1, 1)
		}),
		ZOffset = -1.1
	}),
	Create("ParticleEmitter", {
		Name = "Sparks",
		Acceleration = Vector3.new(0, -0.316, 0),
		Brightness = 3,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 106, 0)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0))
		}),
		Drag = 7,
		FlipbookFramerate = NumberRange.new(0),
		FlipbookStartRandom = true,
		LockedToPart = true,
		Lifetime = NumberRange.new(0.5, 1),
		LightEmission = 1,
		Rate = 6,
		RotSpeed = NumberRange.new(-222, 222),
		Rotation = NumberRange.new(-360, 360),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.1, 0.28, 0.19),
			NumberSequenceKeypoint.new(0.2, 0.217, 0.19),
			NumberSequenceKeypoint.new(0.3, 0.166, 0.166),
			NumberSequenceKeypoint.new(0.4, 0.123, 0.123),
			NumberSequenceKeypoint.new(0.5, 0.0867, 0.0867),
			NumberSequenceKeypoint.new(0.6, 0.0567, 0.0567),
			NumberSequenceKeypoint.new(0.7, 0.0328, 0.0328),
			NumberSequenceKeypoint.new(0.8, 0.0151, 0.0151),
			NumberSequenceKeypoint.new(0.899, 0.139, 0.0713),
			NumberSequenceKeypoint.new(1, 0)
		}),
		Speed = NumberRange.new(0),
		SpreadAngle = Vector2.new(123, 123),
		Texture = "rbxassetid://139936728999517",
		ZOffset = 2
	})
}