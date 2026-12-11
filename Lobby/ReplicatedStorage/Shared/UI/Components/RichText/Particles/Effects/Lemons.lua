local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local Children = Create.Children

return {
	Create("ParticleEmitter", {
		Name = "Bobux",
		Acceleration = Vector3.new(0, -12, 0),
		Brightness = 1.7,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 227, 171)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 227, 171))
		}),
		Drag = 5,
		FlipbookFramerate = NumberRange.new(22, 32),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4,
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(0.5, 1.4),
		LightEmission = 0.1,
		Rate = 6.69,
		RotSpeed = NumberRange.new(-222, 222),
		Rotation = NumberRange.new(-360, 360),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.291907, 0.145953),
			NumberSequenceKeypoint.new(0.1, 0.283942, 0.145953),
			NumberSequenceKeypoint.new(0.2, 0.260823, 0.145953),
			NumberSequenceKeypoint.new(0.3, 0.225041, 0.145953),
			NumberSequenceKeypoint.new(0.4, 0.18085, 0.145953),
			NumberSequenceKeypoint.new(0.5, 0.133659, 0.133659),
			NumberSequenceKeypoint.new(0.6, 0.0889021, 0.0889021),
			NumberSequenceKeypoint.new(0.7, 0.0509812, 0.0509812),
			NumberSequenceKeypoint.new(0.8, 0.0227612, 0.0227612),
			NumberSequenceKeypoint.new(0.9, 0.00565466, 0.00565466),
			NumberSequenceKeypoint.new(1, 0)
		}),
		Speed = NumberRange.new(0, 7.08588),
		SpreadAngle = Vector2.new(44, 44),
		Texture = "rbxassetid://116850928223335",
		ZOffset = -1
	}),
	Create("Attachment", {
		Name = "Center",
		WorldCFrame = CFrame.new(723.448, 6.1, 909, 1, 0, 0, 0, 1, 0, 0, 0, 1),
		[Children] = { Create("ParticleEmitter", {
				Name = "Glow",
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 132, 32)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 132, 32))
				}),
				Lifetime = NumberRange.new(2),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 2,
				Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.3), NumberSequenceKeypoint.new(1, 1.3) }),
				Speed = NumberRange.new(0),
				Squash = NumberSequence.new({ NumberSequenceKeypoint.new(0, -0.9), NumberSequenceKeypoint.new(1, -0.9) }),
				Texture = "rbxassetid://16788448905",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.498313, 0.7625),
					NumberSequenceKeypoint.new(1, 1)
				})
			}) }
	}),
	Create("ParticleEmitter", {
		Name = "Goo",
		Acceleration = Vector3.new(0, -4.336814, 0),
		Brightness = 2,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 250, 90)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 170, 0))
		}),
		EmissionDirection = Enum.NormalId.Back,
		FlipbookFramerate = NumberRange.new(0),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2,
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(0.3, 0.8),
		LightEmission = 0.2,
		LockedToPart = true,
		Rate = 22,
		RotSpeed = NumberRange.new(-22, 22),
		Rotation = NumberRange.new(-360, 360),
		Shape = Enum.ParticleEmitterShape.Sphere,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.306088),
			NumberSequenceKeypoint.new(0.1, 0.38825),
			NumberSequenceKeypoint.new(0.2, 0.439219),
			NumberSequenceKeypoint.new(0.3, 0.478575),
			NumberSequenceKeypoint.new(0.4, 0.510777),
			NumberSequenceKeypoint.new(0.5, 0.53767),
			NumberSequenceKeypoint.new(0.6, 0.560171),
			NumberSequenceKeypoint.new(0.7, 0.578753),
			NumberSequenceKeypoint.new(0.8, 0.593628),
			NumberSequenceKeypoint.new(0.9, 0.604818),
			NumberSequenceKeypoint.new(1, 0.612175),
			NumberSequenceKeypoint.new(1, 0.612175)
		}),
		Speed = NumberRange.new(0, 0.116763),
		SpreadAngle = Vector2.new(-360, 360),
		Texture = "rbxassetid://80114250436548",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.5, 0.24375, 0.14375),
			NumberSequenceKeypoint.new(1, 1)
		}),
		ZOffset = -1.1
	}),
	Create("ParticleEmitter", {
		Name = "Spark",
		Brightness = 4,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(249, 116, 0)),
			ColorSequenceKeypoint.new(0.484429, Color3.fromRGB(249, 218, 63)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(249, 116, 0))
		}),
		Drag = 4,
		Lifetime = NumberRange.new(0.6, 1.2),
		LightEmission = 1,
		LockedToPart = true,
		Rate = 8,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.34632, 0.274949, 0.0509164),
			NumberSequenceKeypoint.new(0.500309, 0.0916496),
			NumberSequenceKeypoint.new(0.647495, 0.254582, 0.0509167),
			NumberSequenceKeypoint.new(1, 0)
		}),
		Speed = NumberRange.new(0),
		SpreadAngle = Vector2.new(-360, 360),
		Texture = "rbxassetid://16845939768",
		ZOffset = 2
	}),
	Create("ParticleEmitter", {
		Name = "TinyDots",
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 136, 32)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 136, 32))
		}),
		Drag = 6,
		FlipbookFramerate = NumberRange.new(0),
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(2, 4),
		LightEmission = 1,
		LightInfluence = 1,
		LockedToPart = true,
		Rate = 4,
		RotSpeed = NumberRange.new(-222, 222),
		Rotation = NumberRange.new(-360, 360),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.5, 0.664273, 0.253169),
			NumberSequenceKeypoint.new(1, 0)
		}),
		Speed = NumberRange.new(0, 2),
		SpreadAngle = Vector2.new(-360, 360),
		Texture = "rbxassetid://11800717040",
		ZOffset = 1
	}),
	Create("ParticleEmitter", {
		Name = "WaterDrops",
		Acceleration = Vector3.new(0, -27.239113, 0),
		Brightness = 3,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(209, 186, 54)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(209, 85, 14))
		}),
		Drag = 12,
		FlipbookFramerate = NumberRange.new(0),
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(0.2, 0.6),
		LightEmission = 1,
		LockedToPart = true,
		Rate = 22,
		RotSpeed = NumberRange.new(-33, 33),
		Rotation = NumberRange.new(-360, 360),
		Shape = Enum.ParticleEmitterShape.Sphere,
		ShapePartial = 0.6,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.0190141, 0.34815, 0.145062),
			NumberSequenceKeypoint.new(1, 0)
		}),
		Speed = NumberRange.new(-3.60258, 3.60258),
		SpreadAngle = Vector2.new(-360, 360),
		Texture = "rbxassetid://104581830276474",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.197065, 0),
			NumberSequenceKeypoint.new(1, 0.6)
		}),
		ZOffset = -0.4
	})
}