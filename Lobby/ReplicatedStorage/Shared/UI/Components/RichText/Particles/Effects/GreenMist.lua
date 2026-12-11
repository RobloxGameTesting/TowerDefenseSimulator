local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

return {
	Create("ParticleEmitter", {
		Name = "BaseSmoke",
		Acceleration = Vector3.new(0, -0.25, 0),
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 202, 135)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 109, 87))
		}),
		FlipbookFramerate = NumberRange.new(0),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2,
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(2, 4),
		LockedToPart = true,
		Rate = 4,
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
		Texture = "rbxassetid://16975237613",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.501, 0.344, 0.238),
			NumberSequenceKeypoint.new(1, 1)
		}),
		ZOffset = -0.9
	}),
	Create("ParticleEmitter", {
		Name = "BaseSmoke",
		Acceleration = Vector3.new(0, -0.25, 0),
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 36, 36)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 109, 87))
		}),
		FlipbookFramerate = NumberRange.new(0),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2,
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(2, 4),
		LockedToPart = true,
		Rate = 11,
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
		Texture = "rbxassetid://16815669870",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.499, 0),
			NumberSequenceKeypoint.new(1, 1)
		}),
		ZOffset = -1
	}),
	Create("ParticleEmitter", {
		Name = "Dots",
		Acceleration = Vector3.new(0, -0.977, 0),
		Brightness = 4,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 255, 51)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 234, 255))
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
	})
}