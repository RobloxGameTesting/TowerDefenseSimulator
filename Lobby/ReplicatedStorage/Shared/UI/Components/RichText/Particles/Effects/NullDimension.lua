local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

return {
	Create("Attachment", {
		Name = "Attachment",
		[Create.Children] = { Create("ParticleEmitter", {
				Name = "Shards",
				Brightness = 4,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(135, 0, 245)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(135, 0, 245))
				}),
				FlipbookFramerate = NumberRange.new(14, 16),
				FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4,
				FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
				Lifetime = NumberRange.new(2, 3),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 1,
				Rotation = NumberRange.new(-360, 360),
				Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.24), NumberSequenceKeypoint.new(1, 1.24) }),
				Speed = NumberRange.new(0.000823),
				Texture = "rbxassetid://120071436306492",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.501, 0),
					NumberSequenceKeypoint.new(1, 1)
				}),
				ZOffset = 0.22
			}) }
	}),
	Create("ParticleEmitter", {
		Name = "BackgroundSmoke",
		Brightness = 12,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(80, 0, 145)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 3, 17))
		}),
		Drag = 3,
		FlipbookFramerate = NumberRange.new(0),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4,
		FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(2, 3),
		LightEmission = 0.1,
		LockedToPart = true,
		Rate = 16,
		RotSpeed = NumberRange.new(-33, 33),
		Rotation = NumberRange.new(-360, 360),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.572, 0.191),
			NumberSequenceKeypoint.new(0.1, 0.745, 0.191),
			NumberSequenceKeypoint.new(0.2, 0.867, 0.191),
			NumberSequenceKeypoint.new(0.3, 0.962, 0.191),
			NumberSequenceKeypoint.new(0.4, 1.04, 0.191),
			NumberSequenceKeypoint.new(0.5, 1.1, 0.191),
			NumberSequenceKeypoint.new(0.6, 1.15, 0.191),
			NumberSequenceKeypoint.new(0.7, 1.19, 0.191),
			NumberSequenceKeypoint.new(0.8, 1.22, 0.191),
			NumberSequenceKeypoint.new(0.9, 1.23, 0.191),
			NumberSequenceKeypoint.new(1, 1.24, 0.191),
			NumberSequenceKeypoint.new(1, 1.24, 0.191)
		}),
		Speed = NumberRange.new(0.0476, 0.238),
		SpreadAngle = Vector2.new(-360, 360),
		Texture = "rbxassetid://17285277195",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.505, 0.246, 0.113),
			NumberSequenceKeypoint.new(1, 1)
		}),
		ZOffset = -0.2
	}),
	Create("ParticleEmitter", {
		Name = "BackgroundSmoke",
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(4, 10, 29)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(4, 10, 29))
		}),
		Drag = 3,
		FlipbookFramerate = NumberRange.new(0),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2,
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(2, 3),
		LightEmission = 0.1,
		LockedToPart = true,
		Rate = 16,
		RotSpeed = NumberRange.new(-33, 33),
		Rotation = NumberRange.new(-360, 360),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.518, 0.173),
			NumberSequenceKeypoint.new(0.1, 0.676, 0.173),
			NumberSequenceKeypoint.new(0.2, 0.786, 0.173),
			NumberSequenceKeypoint.new(0.3, 0.872, 0.173),
			NumberSequenceKeypoint.new(0.4, 0.942, 0.173),
			NumberSequenceKeypoint.new(0.5, 0.999, 0.173),
			NumberSequenceKeypoint.new(0.6, 1.04, 0.173),
			NumberSequenceKeypoint.new(0.7, 1.08, 0.173),
			NumberSequenceKeypoint.new(0.8, 1.1, 0.173),
			NumberSequenceKeypoint.new(0.9, 1.12, 0.173),
			NumberSequenceKeypoint.new(1, 1.12, 0.173),
			NumberSequenceKeypoint.new(1, 1.12, 0.173)
		}),
		Speed = NumberRange.new(0.0432, 0.216),
		SpreadAngle = Vector2.new(-360, 360),
		Texture = "rbxassetid://11881355186",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.497, 0.469, 0.113),
			NumberSequenceKeypoint.new(1, 1)
		}),
		ZOffset = -3
	}),
	Create("ParticleEmitter", {
		Name = "BaseSmoke",
		Acceleration = Vector3.new(0, -1.45, 0),
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(14, 0, 36)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(14, 0, 36))
		}),
		FlipbookFramerate = NumberRange.new(0),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2,
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(1, 2),
		LockedToPart = true,
		Rotation = NumberRange.new(-360, 360),
		Shape = Enum.ParticleEmitterShape.Cylinder,
		ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.338, 0.169),
			NumberSequenceKeypoint.new(0.1, 0.503, 0.169),
			NumberSequenceKeypoint.new(0.2, 0.633, 0.169),
			NumberSequenceKeypoint.new(0.3, 0.736, 0.169),
			NumberSequenceKeypoint.new(0.4, 0.818, 0.169),
			NumberSequenceKeypoint.new(0.5, 0.883, 0.169),
			NumberSequenceKeypoint.new(0.6, 0.933, 0.169),
			NumberSequenceKeypoint.new(0.7, 0.97, 0.169),
			NumberSequenceKeypoint.new(0.8, 0.995, 0.169),
			NumberSequenceKeypoint.new(0.9, 1.01, 0.169),
			NumberSequenceKeypoint.new(1, 1.01, 0.169),
			NumberSequenceKeypoint.new(1, 1.01, 0.169)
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
		Name = "BigFlecks",
		Brightness = 12,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(157, 0, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(157, 0, 255))
		}),
		FlipbookFramerate = NumberRange.new(0),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2,
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(0.5, 1),
		LockedToPart = true,
		Orientation = Enum.ParticleOrientation.VelocityPerpendicular,
		Rate = 5,
		RotSpeed = NumberRange.new(-5, 5),
		Rotation = NumberRange.new(-360, 3600),
		Shape = Enum.ParticleEmitterShape.Sphere,
		ShapePartial = -1,
		ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.37), NumberSequenceKeypoint.new(1, 1.37) }),
		Speed = NumberRange.new(0.00401),
		Texture = "rbxassetid://11496820521",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.496, 1),
			NumberSequenceKeypoint.new(0.599, 0.8, 0.15),
			NumberSequenceKeypoint.new(1, 1)
		}),
		ZOffset = 0.121
	}),
	Create("ParticleEmitter", {
		Name = "Shard1",
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(124, 77, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(47, 34, 255))
		}),
		Drag = 10,
		EmissionDirection = Enum.NormalId.Front,
		FlipbookFramerate = NumberRange.new(12),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid8x8,
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(0.5, 0.9),
		LightEmission = 1,
		LockedToPart = true,
		Orientation = Enum.ParticleOrientation.VelocityParallel,
		Rate = 12,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.0999, 0.662),
			NumberSequenceKeypoint.new(1, 0)
		}),
		Speed = NumberRange.new(-1, 1),
		SpreadAngle = Vector2.new(-360, 360),
		Texture = "rbxassetid://77460092990810"
	})
}