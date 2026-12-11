local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local Children = Create.Children

return {
	Create("ParticleEmitter", {
		Name = "BaseSmoke",
		Acceleration = Vector3.new(0, -0.885, 0),
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(91, 0, 0)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(91, 0, 0))
		}),
		FlipbookFramerate = NumberRange.new(0),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4,
		FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
		Lifetime = NumberRange.new(2),
		LightEmission = 0.1,
		LockedToPart = true,
		Rate = 22,
		RotSpeed = NumberRange.new(-33, 33),
		Rotation = NumberRange.new(-360, 360),
		Shape = Enum.ParticleEmitterShape.Sphere,
		ShapePartial = 0.4,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1, 0.5),
			NumberSequenceKeypoint.new(0.1, 1.04, 0.5),
			NumberSequenceKeypoint.new(0.2, 1.08, 0.5),
			NumberSequenceKeypoint.new(0.3, 1.12, 0.5),
			NumberSequenceKeypoint.new(0.4, 1.16, 0.5),
			NumberSequenceKeypoint.new(0.5, 1.2, 0.5),
			NumberSequenceKeypoint.new(0.6, 1.25, 0.5),
			NumberSequenceKeypoint.new(0.7, 1.3, 0.5),
			NumberSequenceKeypoint.new(0.8, 1.35, 0.5),
			NumberSequenceKeypoint.new(0.9, 1.42, 0.5),
			NumberSequenceKeypoint.new(1, 1.5, 0.5),
			NumberSequenceKeypoint.new(1, 1.5, 0.5)
		}),
		Speed = NumberRange.new(0),
		SpreadAngle = Vector2.new(-360, 360),
		Texture = "rbxassetid://138210092362719",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.499, 0.119, 0.0687),
			NumberSequenceKeypoint.new(1, 1)
		}),
		ZOffset = -0.4
	}),
	Create("ParticleEmitter", {
		Name = "Cards",
		Acceleration = Vector3.new(0, -5.34, 0),
		Brightness = 3,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(226, 226, 226)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(191, 138, 138))
		}),
		Drag = 9,
		FlipbookFramerate = NumberRange.new(14, 22),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4,
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(2, 3),
		LightEmission = 0.2,
		LockedToPart = true,
		Rate = 12,
		RotSpeed = NumberRange.new(-234, 234),
		Rotation = NumberRange.new(-360, 360),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.0677, 0),
			NumberSequenceKeypoint.new(0.1, 0.18, 0.0884),
			NumberSequenceKeypoint.new(0.2, 0.145, 0.0884),
			NumberSequenceKeypoint.new(0.3, 0.115, 0.0884),
			NumberSequenceKeypoint.new(0.4, 0.0888, 0.0884),
			NumberSequenceKeypoint.new(0.5, 0.0652, 0.0652),
			NumberSequenceKeypoint.new(0.6, 0.0446, 0.0446),
			NumberSequenceKeypoint.new(0.7, 0.0271, 0.0271),
			NumberSequenceKeypoint.new(0.8, 0.0132, 0.0132),
			NumberSequenceKeypoint.new(0.9, 0.00371, 0.00371),
			NumberSequenceKeypoint.new(1, 0),
			NumberSequenceKeypoint.new(1, 0)
		}),
		Speed = NumberRange.new(4.86, 9.72),
		SpreadAngle = Vector2.new(44, 44),
		Texture = "rbxassetid://75584906262550",
		ZOffset = 1
	}),
	Create("ParticleEmitter", {
		Name = "DarkSmoke",
		Acceleration = Vector3.new(0, 1.76, 0),
		Brightness = 3,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(216, 0, 4)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0))
		}),
		Drag = 9,
		FlipbookFramerate = NumberRange.new(0),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2,
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(1, 2),
		LockedToPart = true,
		Rate = 22,
		RotSpeed = NumberRange.new(-10, 10),
		Rotation = NumberRange.new(-1000, 1000),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.567, 0.113),
			NumberSequenceKeypoint.new(0.1, 0.719, 0.113),
			NumberSequenceKeypoint.new(0.2, 0.818, 0.113),
			NumberSequenceKeypoint.new(0.3, 0.895, 0.113),
			NumberSequenceKeypoint.new(0.4, 0.959, 0.113),
			NumberSequenceKeypoint.new(0.5, 1.01, 0.113),
			NumberSequenceKeypoint.new(0.6, 1.05, 0.113),
			NumberSequenceKeypoint.new(0.7, 1.09, 0.113),
			NumberSequenceKeypoint.new(0.8, 1.11, 0.113),
			NumberSequenceKeypoint.new(0.9, 1.13, 0.113),
			NumberSequenceKeypoint.new(1, 1.13, 0.113),
			NumberSequenceKeypoint.new(1, 1.13, 0.113)
		}),
		Speed = NumberRange.new(0.876, 2.63),
		SpreadAngle = Vector2.new(-360, 360),
		Texture = "rbxassetid://140150074406640",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.0992, 0.0806, 0.0806),
			NumberSequenceKeypoint.new(1, 1)
		}),
		ZOffset = -1.5
	}),
	Create("ParticleEmitter", {
		Name = "HugeColorFlecks",
		Acceleration = Vector3.new(0, 0.0843, 0),
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 74)),
			ColorSequenceKeypoint.new(0.31, Color3.fromRGB(235, 0, 12)),
			ColorSequenceKeypoint.new(0.571, Color3.fromRGB(242, 0, 22)),
			ColorSequenceKeypoint.new(0.804, Color3.fromRGB(240, 0, 76)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 4))
		}),
		Drag = 6,
		FlipbookFramerate = NumberRange.new(0),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2,
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(1, 2),
		LightEmission = 1,
		LightInfluence = 1,
		Rate = 6,
		RotSpeed = NumberRange.new(-111, 111),
		Rotation = NumberRange.new(-360, 360),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.324, 0.162),
			NumberSequenceKeypoint.new(1, 0.486, 0.162)
		}),
		Speed = NumberRange.new(1.62, 2.43),
		SpreadAngle = Vector2.new(-360, 360),
		Texture = "rbxassetid://12261766960",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1.12),
			NumberSequenceKeypoint.new(0.151, 1.12),
			NumberSequenceKeypoint.new(0.3, 0.706, 0.244),
			NumberSequenceKeypoint.new(0.481, 0.975, 0.15),
			NumberSequenceKeypoint.new(0.614, 0.912, 0.112),
			NumberSequenceKeypoint.new(0.726, 1.03, 0.0796),
			NumberSequenceKeypoint.new(0.835, 0.975, 0.035),
			NumberSequenceKeypoint.new(0.918, 1.07, 0.0247),
			NumberSequenceKeypoint.new(1, 1.12)
		}),
		ZOffset = 1.2
	}),
	Create("ParticleEmitter", {
		Name = "Paper",
		Acceleration = Vector3.new(0, -12, 0),
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(191, 0, 0)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(191, 0, 0))
		}),
		Drag = 9,
		FlipbookFramerate = NumberRange.new(22, 44),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4,
		Lifetime = NumberRange.new(2, 3),
		LockedToPart = true,
		Rate = 12,
		RotSpeed = NumberRange.new(-234, 234),
		Rotation = NumberRange.new(-360, 360),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.0677, 0),
			NumberSequenceKeypoint.new(0.1, 0.193, 0.0947),
			NumberSequenceKeypoint.new(0.2, 0.156, 0.0947),
			NumberSequenceKeypoint.new(0.3, 0.124, 0.0947),
			NumberSequenceKeypoint.new(0.4, 0.0952, 0.0947),
			NumberSequenceKeypoint.new(0.5, 0.0699, 0.0699),
			NumberSequenceKeypoint.new(0.6, 0.0478, 0.0478),
			NumberSequenceKeypoint.new(0.7, 0.0291, 0.0291),
			NumberSequenceKeypoint.new(0.8, 0.0142, 0.0142),
			NumberSequenceKeypoint.new(0.9, 0.00397, 0.00397),
			NumberSequenceKeypoint.new(1, 0),
			NumberSequenceKeypoint.new(1, 0)
		}),
		Speed = NumberRange.new(5.21, 10.4),
		SpreadAngle = Vector2.new(44, 44),
		Texture = "rbxassetid://127220417319809",
		ZOffset = -0.2
	}),
	Create("ParticleEmitter", {
		Name = "TinySparks",
		Acceleration = Vector3.new(0, 0.611, 0),
		Brightness = 4,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 166, 41)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0))
		}),
		Drag = 1,
		EmissionDirection = Enum.NormalId.Left,
		FlipbookFramerate = NumberRange.new(0),
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(0.6, 1.3),
		Rate = 22,
		Shape = Enum.ParticleEmitterShape.Sphere,
		ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.0993, 0.316, 0.0774),
			NumberSequenceKeypoint.new(0.299, 0.0351, 0.0351),
			NumberSequenceKeypoint.new(1, 0)
		}),
		Speed = NumberRange.new(-0.122, 0.122),
		Texture = "rbxassetid://116513156053225",
		ZOffset = 2
	})
}