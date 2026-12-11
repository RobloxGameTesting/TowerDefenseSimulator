local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local Children = Create.Children

return {
	Create("Attachment", {
		Name = "Bubbles1",
		CFrame = CFrame.new(1.83135986, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
		[Children] = { Create("Beam", {
				Name = "Beam",
				Brightness = 3,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 242, 255)),
					ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 242, 255))
				}),
				FaceCamera = true,
				LightEmission = 1,
				Texture = "rbxassetid://125005655733888",
				TextureLength = 1.2,
				TextureMode = Enum.TextureMode.Static,
				TextureSpeed = 0.3,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.499, 0),
					NumberSequenceKeypoint.new(1, 1)
				}),
				Width0 = 1.25,
				Width1 = 1.25
			}) }
	}),
	Create("Attachment", {
		Name = "Bubbles2",
		CFrame = CFrame.new(-1.79083252, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1)
	}),
	Create("ParticleEmitter", {
		Name = "BackgroundSmoke",
		Acceleration = Vector3.new(0, 0.113, 0),
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 167, 218)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 167, 218))
		}),
		Drag = 3,
		FlipbookFramerate = NumberRange.new(0),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2,
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(2, 4),
		LightEmission = 0.24,
		LockedToPart = true,
		Rate = 18,
		RotSpeed = NumberRange.new(-33, 33),
		Rotation = NumberRange.new(-360, 360),
		Shape = Enum.ParticleEmitterShape.Sphere,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.282),
			NumberSequenceKeypoint.new(0.1, 0.434),
			NumberSequenceKeypoint.new(0.2, 0.528),
			NumberSequenceKeypoint.new(0.3, 0.601),
			NumberSequenceKeypoint.new(0.4, 0.66),
			NumberSequenceKeypoint.new(0.5, 0.71),
			NumberSequenceKeypoint.new(0.6, 0.751),
			NumberSequenceKeypoint.new(0.7, 0.786),
			NumberSequenceKeypoint.new(0.8, 0.813),
			NumberSequenceKeypoint.new(0.9, 0.834),
			NumberSequenceKeypoint.new(1, 0.847),
			NumberSequenceKeypoint.new(1, 0.847)
		}),
		Speed = NumberRange.new(0, 0.282),
		Texture = "rbxassetid://11881355186",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.5, 0.235, 0.141),
			NumberSequenceKeypoint.new(1, 1)
		}),
		ZOffset = -1
	}),
	Create("ParticleEmitter", {
		Name = "BrightCaustic",
		Brightness = 4,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(220, 225, 225)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(220, 225, 225))
		}),
		FlipbookFramerate = NumberRange.new(0),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4,
		FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
		Lifetime = NumberRange.new(2),
		LightEmission = 1,
		LockedToPart = true,
		Rate = 6,
		Rotation = NumberRange.new(-360, 360),
		Shape = Enum.ParticleEmitterShape.Disc,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.31, 0.124),
			NumberSequenceKeypoint.new(0.1, 0.359, 0.124),
			NumberSequenceKeypoint.new(0.2, 0.393, 0.124),
			NumberSequenceKeypoint.new(0.3, 0.418, 0.124),
			NumberSequenceKeypoint.new(0.4, 0.439, 0.124),
			NumberSequenceKeypoint.new(0.5, 0.456, 0.124),
			NumberSequenceKeypoint.new(0.6, 0.469, 0.124),
			NumberSequenceKeypoint.new(0.7, 0.48, 0.124),
			NumberSequenceKeypoint.new(0.8, 0.488, 0.124),
			NumberSequenceKeypoint.new(0.9, 0.494, 0.124),
			NumberSequenceKeypoint.new(1, 0.496, 0.124),
			NumberSequenceKeypoint.new(1, 0.496, 0.124)
		}),
		Speed = NumberRange.new(0.0062),
		Texture = "rbxassetid://107912029248798",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.5, 0.606, 0.00625),
			NumberSequenceKeypoint.new(1, 1)
		}),
		ZOffset = 1.5
	}),
	Create("ParticleEmitter", {
		Name = "Dots",
		Acceleration = Vector3.new(0, 0.25, 0),
		Brightness = 12,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(135, 243, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(135, 243, 255))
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
			NumberSequenceKeypoint.new(0.13, 0.123, 0.0197),
			NumberSequenceKeypoint.new(0.3, 0.066, 0.0275),
			NumberSequenceKeypoint.new(0.4, 0.226, 0.0373),
			NumberSequenceKeypoint.new(0.5, 0.17, 0.0472),
			NumberSequenceKeypoint.new(0.6, 0.0377, 0.0374),
			NumberSequenceKeypoint.new(0.698, 0.0755, 0.0282),
			NumberSequenceKeypoint.new(0.799, 0.208, 0.0383),
			NumberSequenceKeypoint.new(0.895, 0.142, 0.0487),
			NumberSequenceKeypoint.new(1, 0)
		}),
		Speed = NumberRange.new(0),
		SpreadAngle = Vector2.new(-360, 360),
		Texture = "rbxassetid://16815709936",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.497, 0.462, 0.137),
			NumberSequenceKeypoint.new(1, 1)
		}),
		ZOffset = 1
	}),
	Create("ParticleEmitter", {
		Name = "FainRays",
		Brightness = 5,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 17, 63)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 132, 255))
		}),
		Drag = 0.001,
		EmissionDirection = Enum.NormalId.Front,
		FlipbookFramerate = NumberRange.new(0.75),
		Lifetime = NumberRange.new(4, 10),
		LightEmission = 1,
		LockedToPart = true,
		Orientation = Enum.ParticleOrientation.VelocityPerpendicular,
		Rate = 1,
		Rotation = NumberRange.new(130),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.0781, 0.0703),
			NumberSequenceKeypoint.new(1, 0.594, 0.0312)
		}),
		Speed = NumberRange.new(0.00625, 0.0125),
		Squash = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1, 2),
			NumberSequenceKeypoint.new(0.1, 1.84, 2),
			NumberSequenceKeypoint.new(0.2, 2.3, 2),
			NumberSequenceKeypoint.new(0.3, 2.6, 2),
			NumberSequenceKeypoint.new(0.4, 2.81, 2),
			NumberSequenceKeypoint.new(0.5, 2.98, 2),
			NumberSequenceKeypoint.new(0.6, 3.14, 2),
			NumberSequenceKeypoint.new(0.7, 3.31, 2),
			NumberSequenceKeypoint.new(0.8, 3.55, 2),
			NumberSequenceKeypoint.new(0.9, 3.93, 2),
			NumberSequenceKeypoint.new(1, 5, 2),
			NumberSequenceKeypoint.new(1, 5, 2)
		}),
		Texture = "rbxassetid://16896733834",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.276, 0.975),
			NumberSequenceKeypoint.new(0.501, 0.719, 0.0562),
			NumberSequenceKeypoint.new(0.747, 0.944),
			NumberSequenceKeypoint.new(1, 1)
		})
	}),
	Create("ParticleEmitter", {
		Name = "GlowBubbles",
		Acceleration = Vector3.new(0, 0.25, 0),
		Brightness = 3,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(175, 203, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(175, 203, 255))
		}),
		Drag = 3,
		FlipbookFramerate = NumberRange.new(0),
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(2, 4),
		LightEmission = 1,
		LockedToPart = true,
		Rate = 2,
		RotSpeed = NumberRange.new(-33, 33),
		Rotation = NumberRange.new(-360, 360),
		ShapePartial = 0.4,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.13, 0.123, 0.0197),
			NumberSequenceKeypoint.new(0.3, 0.066, 0.0275),
			NumberSequenceKeypoint.new(0.4, 0.226, 0.0373),
			NumberSequenceKeypoint.new(0.5, 0.17, 0.0472),
			NumberSequenceKeypoint.new(0.6, 0.0377, 0.0374),
			NumberSequenceKeypoint.new(0.698, 0.0755, 0.0282),
			NumberSequenceKeypoint.new(0.799, 0.208, 0.0383),
			NumberSequenceKeypoint.new(0.895, 0.142, 0.0487),
			NumberSequenceKeypoint.new(1, 0)
		}),
		Speed = NumberRange.new(0),
		SpreadAngle = Vector2.new(-360, 360),
		Texture = "rbxassetid://112108947199842",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.197, 0.219, 0.137),
			NumberSequenceKeypoint.new(0.901, 0.301, 0.11),
			NumberSequenceKeypoint.new(1, 1)
		}),
		ZOffset = 1.2
	}),
	Create("ParticleEmitter", {
		Name = "Spark",
		Acceleration = Vector3.new(0, -0.2, 0),
		Brightness = 2,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(249, 225, 197)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(249, 225, 197))
		}),
		Drag = 4,
		FlipbookFramerate = NumberRange.new(0),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2,
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(2, 3),
		LightEmission = 0.05,
		LockedToPart = true,
		Rate = 2,
		RotSpeed = NumberRange.new(-33, 33),
		Rotation = NumberRange.new(-360, 360),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.499, 0.281, 0.0669),
			NumberSequenceKeypoint.new(1, 0)
		}),
		Speed = NumberRange.new(0),
		SpreadAngle = Vector2.new(-360, 360),
		Texture = "rbxassetid://120701894600897",
		ZOffset = 1.5
	})
}