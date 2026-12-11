local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local Children = Create.Children

return {
	Create("ParticleEmitter", {
		Name = "Bubblews",
		Acceleration = Vector3.new(0, 0.3, 0),
		Brightness = 1.25,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(171, 240, 255)),
			ColorSequenceKeypoint.new(0.201, Color3.fromRGB(239, 179, 255)),
			ColorSequenceKeypoint.new(0.332, Color3.fromRGB(104, 255, 101)),
			ColorSequenceKeypoint.new(0.472, Color3.fromRGB(93, 255, 255)),
			ColorSequenceKeypoint.new(0.576, Color3.fromRGB(128, 140, 251)),
			ColorSequenceKeypoint.new(0.718, Color3.fromRGB(235, 102, 173)),
			ColorSequenceKeypoint.new(0.844, Color3.fromRGB(236, 246, 45)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(71, 255, 86))
		}),
		Drag = 6,
		FlipbookFramerate = NumberRange.new(12),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4,
		FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(1.6, 2.4),
		LightEmission = 1,
		LockedToPart = true,
		Rate = 8,
		Shape = Enum.ParticleEmitterShape.Disc,
		ShapePartial = 0.5,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.05, 0.1, 0.05),
			NumberSequenceKeypoint.new(0.0732, 0.235, 0.05),
			NumberSequenceKeypoint.new(0.1, 0.1, 0.0634),
			NumberSequenceKeypoint.new(0.929, 0.1, 0.0902),
			NumberSequenceKeypoint.new(1, 0.3, 0.05)
		}),
		Speed = NumberRange.new(1, 2),
		SpreadAngle = Vector2.new(-360, 360),
		Squash = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.195, -0.0867, 0.0347),
			NumberSequenceKeypoint.new(0.353, 0.0694, 0.0284),
			NumberSequenceKeypoint.new(0.435, -0.052, 0.0246),
			NumberSequenceKeypoint.new(0.5, 0.0347, 0.0215),
			NumberSequenceKeypoint.new(0.702, -0.0347, 0.0131),
			NumberSequenceKeypoint.new(0.862, 0.052, 0.0426),
			NumberSequenceKeypoint.new(0.918, -0.0867, 0.0188),
			NumberSequenceKeypoint.new(0.968, 0.0694, 0.00997),
			NumberSequenceKeypoint.new(1, -0.225)
		}),
		Texture = "rbxassetid://14975057231",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.399, 0.05),
			NumberSequenceKeypoint.new(0.703, 0.206),
			NumberSequenceKeypoint.new(0.901, 0.506),
			NumberSequenceKeypoint.new(1, 1)
		})
	}),
	Create("ParticleEmitter", {
		Name = "Ducky_L",
		Acceleration = Vector3.new(1, -0.2, 0),
		Brightness = 2.3,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 241, 161)),
			ColorSequenceKeypoint.new(0.637, Color3.fromRGB(255, 164, 13)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 140, 0))
		}),
		Drag = 5,
		EmissionDirection = Enum.NormalId.Right,
		FlipbookFramerate = NumberRange.new(14, 26),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4,
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(1, 2),
		LightEmission = 0.1,
		LockedToPart = true,
		Rate = 2,
		RotSpeed = NumberRange.new(-2, 2),
		Rotation = NumberRange.new(-5, 5),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.2, 0.241),
			NumberSequenceKeypoint.new(0.231, 0.361),
			NumberSequenceKeypoint.new(0.28, 0.12),
			NumberSequenceKeypoint.new(0.3, 0.241, 0.0669),
			NumberSequenceKeypoint.new(0.967, 0.201, 0.0535),
			NumberSequenceKeypoint.new(1, 0)
		}),
		Speed = NumberRange.new(-1, -0.5),
		SpreadAngle = Vector2.new(44, 44),
		Texture = "rbxassetid://76571370937351",
		ZOffset = -1
	}),
	Create("ParticleEmitter", {
		Name = "Ducky_R",
		Acceleration = Vector3.new(-1, -0.2, 0),
		Brightness = 2.3,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 241, 161)),
			ColorSequenceKeypoint.new(0.637, Color3.fromRGB(255, 164, 13)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 140, 0))
		}),
		Drag = 5,
		EmissionDirection = Enum.NormalId.Right,
		FlipbookFramerate = NumberRange.new(14, 26),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4,
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(1, 2),
		LightEmission = 0.1,
		LockedToPart = true,
		Rate = 2,
		RotSpeed = NumberRange.new(-2, 2),
		Rotation = NumberRange.new(-5, 5),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.2, 0.241),
			NumberSequenceKeypoint.new(0.231, 0.361),
			NumberSequenceKeypoint.new(0.28, 0.12),
			NumberSequenceKeypoint.new(0.3, 0.241, 0.0669),
			NumberSequenceKeypoint.new(0.967, 0.201, 0.0535),
			NumberSequenceKeypoint.new(1, 0)
		}),
		Speed = NumberRange.new(1),
		SpreadAngle = Vector2.new(44, 44),
		Texture = "rbxassetid://77313345818513"
	}),
	Create("ParticleEmitter", {
		Name = "GlowingSmoke",
		Acceleration = Vector3.new(0.5, 2, 0.05),
		Brightness = 2,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(204, 224, 241)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(204, 224, 241))
		}),
		Drag = 6,
		EmissionDirection = Enum.NormalId.Bottom,
		FlipbookFramerate = NumberRange.new(0),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4,
		FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(4, 5),
		LightEmission = 0.1,
		LockedToPart = true,
		Rate = 9,
		RotSpeed = NumberRange.new(-33, 33),
		Rotation = NumberRange.new(-360, 360),
		ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.55, 0.275),
			NumberSequenceKeypoint.new(0.1, 0.755, 0.275),
			NumberSequenceKeypoint.new(0.2, 0.84, 0.275),
			NumberSequenceKeypoint.new(0.3, 0.904, 0.275),
			NumberSequenceKeypoint.new(0.4, 0.955, 0.275),
			NumberSequenceKeypoint.new(0.5, 0.997, 0.275),
			NumberSequenceKeypoint.new(0.6, 1.03, 0.275),
			NumberSequenceKeypoint.new(0.7, 1.06, 0.275),
			NumberSequenceKeypoint.new(0.8, 1.08, 0.275),
			NumberSequenceKeypoint.new(0.9, 1.09, 0.275),
			NumberSequenceKeypoint.new(1, 1.1, 0.275)
		}),
		Speed = NumberRange.new(-1, 1),
		SpreadAngle = Vector2.new(-360, 360),
		Texture = "rbxassetid://100955035693286",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.0684, 0.731, 0.075),
			NumberSequenceKeypoint.new(1, 1)
		}),
		ZOffset = 0.5
	}),
	Create("ParticleEmitter", {
		Name = "Goo",
		Acceleration = Vector3.new(0, -0.472, 0),
		Brightness = 2,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(151, 201, 255)),
			ColorSequenceKeypoint.new(0.304, Color3.fromRGB(80, 145, 206)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(239, 239, 239))
		}),
		EmissionDirection = Enum.NormalId.Bottom,
		FlipbookFramerate = NumberRange.new(0),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2,
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(1, 2),
		LightEmission = 0.2,
		LockedToPart = true,
		Rate = 12,
		RotSpeed = NumberRange.new(-22, 22),
		Rotation = NumberRange.new(-360, 360),
		ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.226),
			NumberSequenceKeypoint.new(0.1, 0.286),
			NumberSequenceKeypoint.new(0.2, 0.324),
			NumberSequenceKeypoint.new(0.3, 0.353),
			NumberSequenceKeypoint.new(0.4, 0.377),
			NumberSequenceKeypoint.new(0.5, 0.396),
			NumberSequenceKeypoint.new(0.6, 0.413),
			NumberSequenceKeypoint.new(0.7, 0.427),
			NumberSequenceKeypoint.new(0.8, 0.438),
			NumberSequenceKeypoint.new(0.9, 0.446),
			NumberSequenceKeypoint.new(1, 0.451),
			NumberSequenceKeypoint.new(1, 0.451)
		}),
		Speed = NumberRange.new(0, 0.0861),
		SpreadAngle = Vector2.new(-360, 360),
		Texture = "rbxassetid://80114250436548",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.5, 0.244, 0.144),
			NumberSequenceKeypoint.new(1, 1)
		}),
		ZOffset = -1.1
	}),
	Create("ParticleEmitter", {
		Name = "RainbowSpark",
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 4)),
			ColorSequenceKeypoint.new(0.0865, Color3.fromRGB(255, 0, 212)),
			ColorSequenceKeypoint.new(0.166, Color3.fromRGB(21, 0, 255)),
			ColorSequenceKeypoint.new(0.303, Color3.fromRGB(0, 229, 255)),
			ColorSequenceKeypoint.new(0.472, Color3.fromRGB(38, 255, 0)),
			ColorSequenceKeypoint.new(0.663, Color3.fromRGB(174, 255, 0)),
			ColorSequenceKeypoint.new(0.782, Color3.fromRGB(251, 255, 0)),
			ColorSequenceKeypoint.new(0.927, Color3.fromRGB(255, 183, 0)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0))
		}),
		Drag = 4,
		FlipbookFramerate = NumberRange.new(0),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2,
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(1, 4),
		LightEmission = 1,
		LightInfluence = 1,
		LockedToPart = true,
		Rate = 12,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.186, 0),
			NumberSequenceKeypoint.new(0.314, 0.0865, 0.0432),
			NumberSequenceKeypoint.new(0.434, 0),
			NumberSequenceKeypoint.new(0.692, 0),
			NumberSequenceKeypoint.new(0.798, 0.104, 0.0692),
			NumberSequenceKeypoint.new(1, 0)
		}),
		Speed = NumberRange.new(-0.167, 0.167),
		SpreadAngle = Vector2.new(90, 90),
		Texture = "rbxassetid://13175392085"
	})
}