local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local Children = Create.Children

return {
	Create("Attachment", {
		Name = "1",
		CFrame = CFrame.new(-2.00054932, -0.13983202, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
		[Children] = { Create("Beam", {
				Name = "GlowBeam",
				Brightness = 3,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 167, 16)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 137, 69))
				}),
				LightEmission = 1,
				Segments = 25,
				Texture = "rbxassetid://116892796441655",
				TextureLength = 0.3,
				TextureSpeed = 0.1,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.493, 0.584),
					NumberSequenceKeypoint.new(1, 1)
				}),
				Width0 = 1.25,
				Width1 = 1.25,
				ZOffset = 0.3
			}) }
	}),
	Create("Attachment", {
		Name = "2",
		CFrame = CFrame.new(2.00097656, 0.0866088867, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1)
	}),
	Create("ParticleEmitter", {
		Name = "BackgroundSmokeGlowing",
		Acceleration = Vector3.new(0.776, -0.115, 0),
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(33, 17, 8)),
			ColorSequenceKeypoint.new(0.544, Color3.fromRGB(49, 16, 1)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(150, 0, 0))
		}),
		Drag = 3,
		EmissionDirection = Enum.NormalId.Left,
		FlipbookFramerate = NumberRange.new(0),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2,
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(2, 4),
		LockedToPart = true,
		Rate = 12,
		RotSpeed = NumberRange.new(-11, 11),
		Rotation = NumberRange.new(-360, 360),
		Shape = Enum.ParticleEmitterShape.Sphere,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.229),
			NumberSequenceKeypoint.new(0.1, 0.402),
			NumberSequenceKeypoint.new(0.2, 0.507),
			NumberSequenceKeypoint.new(0.3, 0.585),
			NumberSequenceKeypoint.new(0.4, 0.646),
			NumberSequenceKeypoint.new(0.5, 0.695),
			NumberSequenceKeypoint.new(0.6, 0.734),
			NumberSequenceKeypoint.new(0.7, 0.763),
			NumberSequenceKeypoint.new(0.8, 0.784),
			NumberSequenceKeypoint.new(0.9, 0.797),
			NumberSequenceKeypoint.new(1, 0.802),
			NumberSequenceKeypoint.new(1, 0.802)
		}),
		Speed = NumberRange.new(0, 0.115),
		Texture = "rbxassetid://133355140520916",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.499, 0.412, 0.156),
			NumberSequenceKeypoint.new(1, 1)
		}),
		ZOffset = -0.2
	}),
	Create("ParticleEmitter", {
		Name = "Dots",
		Acceleration = Vector3.new(4, 3.43, 0),
		Brightness = 8,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 179, 0)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 38, 0))
		}),
		Drag = 6,
		EmissionDirection = Enum.NormalId.Left,
		FlipbookFramerate = NumberRange.new(0),
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(0.4, 1.5),
		LightEmission = 1,
		LockedToPart = true,
		Rate = 14,
		RotSpeed = NumberRange.new(-321, 321),
		Rotation = NumberRange.new(-360, 360),
		ShapeInOut = Enum.ParticleEmitterShapeInOut.InAndOut,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.5, 0.195, 0.073),
			NumberSequenceKeypoint.new(1, 0)
		}),
		Speed = NumberRange.new(-0.822, 0.822),
		SpreadAngle = Vector2.new(25, 180),
		Squash = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 0.1) }),
		Texture = "rbxassetid://11800717040",
		ZOffset = 1
	}),
	Create("ParticleEmitter", {
		Name = "GlowSmoke",
		Acceleration = Vector3.new(4, 0.75, 0),
		Brightness = 1.5,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(229, 164, 0)),
			ColorSequenceKeypoint.new(0.259, Color3.fromRGB(154, 31, 0)),
			ColorSequenceKeypoint.new(0.826, Color3.fromRGB(0, 0, 0)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0))
		}),
		Drag = 2,
		FlipbookFramerate = NumberRange.new(0),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2,
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(0.5, 1.5),
		LightEmission = 1,
		LockedToPart = true,
		Rate = 12,
		RotSpeed = NumberRange.new(-22, 22),
		Rotation = NumberRange.new(-360, 360),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.1, 0.291),
			NumberSequenceKeypoint.new(0.2, 0.402),
			NumberSequenceKeypoint.new(0.3, 0.49),
			NumberSequenceKeypoint.new(0.4, 0.561),
			NumberSequenceKeypoint.new(0.5, 0.619),
			NumberSequenceKeypoint.new(0.6, 0.666),
			NumberSequenceKeypoint.new(0.7, 0.703),
			NumberSequenceKeypoint.new(0.8, 0.729),
			NumberSequenceKeypoint.new(0.9, 0.745),
			NumberSequenceKeypoint.new(1, 0.75),
			NumberSequenceKeypoint.new(1, 0.75)
		}),
		Speed = NumberRange.new(0.5, 1),
		SpreadAngle = Vector2.new(11, 1),
		Texture = "rbxassetid://88233404886395",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.0215, 0.739),
			NumberSequenceKeypoint.new(0.0446, 0.5),
			NumberSequenceKeypoint.new(0.0988, 0.341),
			NumberSequenceKeypoint.new(0.198, 0.248),
			NumberSequenceKeypoint.new(0.297, 0.252),
			NumberSequenceKeypoint.new(0.4, 0.341),
			NumberSequenceKeypoint.new(0.5, 0.492),
			NumberSequenceKeypoint.new(0.6, 0.672),
			NumberSequenceKeypoint.new(0.7, 0.822),
			NumberSequenceKeypoint.new(0.8, 0.926),
			NumberSequenceKeypoint.new(0.9, 0.983),
			NumberSequenceKeypoint.new(1, 1)
		}),
		WindAffectsDrag = true,
		ZOffset = -0.1
	}),
	Create("ParticleEmitter", {
		Name = "Tumbleweed",
		Acceleration = Vector3.new(3, 0, 0),
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(208, 159, 110)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(83, 53, 32))
		}),
		Drag = 4,
		FlipbookFramerate = NumberRange.new(12, 22),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4,
		Lifetime = NumberRange.new(1, 1.5),
		LockedToPart = true,
		Rate = 3,
		Rotation = NumberRange.new(-5, 0.5),
		ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.4, 0.2), NumberSequenceKeypoint.new(1, 0.4, 0.2) }),
		Speed = NumberRange.new(0),
		Texture = "rbxassetid://109381491899428",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.101, 0),
			NumberSequenceKeypoint.new(0.701, 0),
			NumberSequenceKeypoint.new(1, 1)
		})
	})
}